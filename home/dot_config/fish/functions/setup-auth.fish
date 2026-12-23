function setup-auth --description 'Pull SSH key and host config from 1Password once so agents never hit 1Password prompts'
    if not command -q op
        echo "Error: 1Password CLI (`op`) not found. Run `chezmoi apply` first." >&2
        return 1
    end

    if not op vault list >/dev/null 2>&1
        echo "Sign into 1Password, enable Settings → Developer → CLI integration, then re-run `setup-auth`." >&2
        return 1
    end

    mkdir -p ~/.ssh ~/.ssh/sockets
    chmod 700 ~/.ssh

    # 1. Resolve the SSH key item in 1Password.
    set -l priv_ref
    set -l pub_ref

    if test (count $argv) -ge 1
        set -l arg $argv[1]
        if string match -q 'op://*' -- $arg
            set -l base (string replace -r '/+$' '' -- $arg)
            set priv_ref "$base/private key?ssh-format=openssh"
            set pub_ref "$base/public key"
        else
            set priv_ref "op://Personal/$arg/private key?ssh-format=openssh"
            set pub_ref "op://Personal/$arg/public key"
        end
    else
        set -l items (op item list --categories "SSH Key" --format json 2>/dev/null | jq -r '.[] | "\(.vault.id)\t\(.id)\t\(.vault.name): \(.title)"')
        if test (count $items) -eq 0
            echo "Error: No SSH Key items found in 1Password. Pass an explicit item name: setup-auth \"My Key\"" >&2
            return 1
        end

        set -l chosen
        if test (count $items) -eq 1
            set chosen $items[1]
        else
            set chosen (printf '%s\n' $items | fzf --delimiter='\t' --with-nth=3 --prompt='Select SSH key from 1Password > ')
            if test -z "$chosen"
                echo "Cancelled."
                return 1
            end
        end

        set -l parts (string split \t -- $chosen)
        set -l vault_id $parts[1]
        set -l item_id $parts[2]
        echo "Using 1Password item: $parts[3]"
        set priv_ref "op://$vault_id/$item_id/private key?ssh-format=openssh"
        set pub_ref "op://$vault_id/$item_id/public key"
    end

    # 2. Export private & public key locally (atomic write with 600 perms).
    set -l tmp_priv (mktemp ~/.ssh/.id_ed25519.XXXXXX)
    set -l tmp_pub (mktemp ~/.ssh/.id_ed25519.pub.XXXXXX)
    chmod 600 $tmp_priv
    chmod 644 $tmp_pub

    if not op read "$priv_ref" >$tmp_priv
        rm -f $tmp_priv $tmp_pub
        echo "Error: Failed to read private key from $priv_ref" >&2
        return 1
    end

    if not head -n 1 $tmp_priv | string match -q -- '-----BEGIN *PRIVATE KEY-----'
        rm -f $tmp_priv $tmp_pub
        echo "Error: Exported key does not look like an OpenSSH private key." >&2
        return 1
    end

    if not op read "$pub_ref" >$tmp_pub
        rm -f $tmp_priv $tmp_pub
        echo "Error: Failed to read public key from $pub_ref" >&2
        return 1
    end

    mv -f $tmp_priv ~/.ssh/id_ed25519
    mv -f $tmp_pub ~/.ssh/id_ed25519.pub
    chmod 600 ~/.ssh/id_ed25519
    chmod 644 ~/.ssh/id_ed25519.pub
    echo "Wrote ~/.ssh/id_ed25519 and ~/.ssh/id_ed25519.pub"

    ssh-add --apple-use-keychain ~/.ssh/id_ed25519 >/dev/null 2>&1
    or ssh-add ~/.ssh/id_ed25519 >/dev/null 2>&1
    or true

    # 3. Restore private SSH host config if present in 1Password.
    set -l tmp_cfg (mktemp ~/.ssh/.config.local.XXXXXX)
    chmod 600 $tmp_cfg
    if op read "op://Personal/ssh-hosts/notesPlain" >$tmp_cfg 2>/dev/null
        mv -f $tmp_cfg ~/.ssh/config.local
        chmod 600 ~/.ssh/config.local
        echo "Restored ~/.ssh/config.local"
    else
        rm -f $tmp_cfg
        echo "Skipped ~/.ssh/config.local (op://Personal/ssh-hosts/notesPlain not found)"
    end

    # 4. Authenticate GitHub CLI if needed.
    if command -q gh
        if not gh auth status >/dev/null 2>&1
            echo "Authenticating GitHub CLI..."
            gh auth login --git-protocol ssh --web
        else
            echo "GitHub CLI already authenticated."
        end
    end

    # 5. Ensure GitHub's official ED25519 host key is in known_hosts so
    # non-interactive SSH/git pushes never fail on a fresh Mac.
    if not ssh-keygen -F github.com >/dev/null 2>&1
        echo "github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl" >>~/.ssh/known_hosts
        chmod 644 ~/.ssh/known_hosts
    end

    # 6. Verify GitHub SSH works non-interactively (no 1Password prompt).
    set -l ssh_out (ssh -T -o BatchMode=yes -o ConnectTimeout=5 git@github.com 2>&1)
    if string match -q '*successfully authenticated*' -- "$ssh_out"
        echo "GitHub SSH verified (non-interactive, no 1Password)."
    else
        echo "Warning: GitHub SSH check returned: $ssh_out" >&2
    end
end
