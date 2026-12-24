function doctor --description 'Verify MacBook AI dev toolchain, agent PATH, and 1Password-free Git/SSH'
    set -l failures 0

    function _ok
        printf '\e[32m[ok]\e[0m   %s\n' "$argv"
    end
    function _warn
        printf '\e[33m[warn]\e[0m %s\n' "$argv"
    end
    function _fail
        printf '\e[31m[fail]\e[0m %s\n' "$argv"
    end

    echo "=== Agent shell PATH (non-interactive & login zsh) ==="
    set -l required_tools brew git mise node pnpm bun python uv go cargo gh rg fd jq direnv codex
    set -l missing_nonint
    set -l missing_login

    for tool in $required_tools
        if not zsh -c "command -v $tool >/dev/null 2>&1"
            set -a missing_nonint $tool
        end
        if not zsh -lc "command -v $tool >/dev/null 2>&1"
            set -a missing_login $tool
        end
    end

    if test (count $missing_nonint) -eq 0 -a (count $missing_login) -eq 0
        _ok "All "(count $required_tools)" dev/AI tools resolve in both zsh -c and zsh -lc"
    else
        if test (count $missing_nonint) -gt 0
            _fail "Missing in non-interactive zsh (-c): "(string join ', ' $missing_nonint)
            set failures (math $failures + 1)
        end
        if test (count $missing_login) -gt 0
            _fail "Missing in login zsh (-lc): "(string join ', ' $missing_login)
            set failures (math $failures + 1)
        end
    end

    set -l zsh_git (zsh -c 'command -v git' 2>/dev/null)
    if test "$zsh_git" = "/opt/homebrew/bin/git"
        _ok "Agent zsh uses Homebrew git ($zsh_git)"
    else
        _warn "Agent zsh uses $zsh_git (expected /opt/homebrew/bin/git)"
    end

    echo ""
    echo "=== Git & SSH (1Password-free for agents) ==="
    set -l sign_prog (git config --get gpg.ssh.program 2>/dev/null)
    if test -z "$sign_prog"
        _ok "git commit signing uses native ssh-keygen (no op-ssh-sign)"
    else if string match -qi '*1password*' -- "$sign_prog"
        _fail "gpg.ssh.program still points to 1Password ($sign_prog)"
        set failures (math $failures + 1)
    else
        _warn "Custom gpg.ssh.program set: $sign_prog"
    end

    set -l gh_agent (ssh -G github.com 2>/dev/null | awk 'tolower($1)=="identityagent"{$1=""; print}')
    if string match -qi '*1password*' -- "$gh_agent"
        _fail "ssh github.com still uses 1Password IdentityAgent ($gh_agent)"
        set failures (math $failures + 1)
    else
        _ok "ssh github.com does not use 1Password agent"
    end

    set -l prod_agent (ssh -G example-prod 2>/dev/null | awk 'tolower($1)=="identityagent"{$1=""; print}')
    if string match -qi '*1password*' -- "$prod_agent"
        _ok "ssh *-prod servers use 1Password SSH agent"
    else
        _warn "ssh *-prod servers are not using 1Password SSH agent"
    end

    if test -f ~/.ssh/id_ed25519
        set -l perms (stat -f '%Lp' ~/.ssh/id_ed25519)
        if test "$perms" = "600"
            _ok "Local SSH key present (~/.ssh/id_ed25519, mode 600)"
        else
            _fail "~/.ssh/id_ed25519 has mode $perms (should be 600)"
            set failures (math $failures + 1)
        end
    else
        _fail "~/.ssh/id_ed25519 missing — run `setup-auth` to pull it from 1Password"
        set failures (math $failures + 1)
    end

    set -l sign_key (git config --get user.signingkey 2>/dev/null)
    set -l expanded_key (string replace -r '^~' "$HOME" -- "$sign_key")
    if test -n "$expanded_key" -a -f "$expanded_key"
        _ok "Git signing key exists ($sign_key)"
    else
        _fail "Git signing key missing ($sign_key)"
        set failures (math $failures + 1)
    end

    set -l ssh_out (ssh -T -o BatchMode=yes -o ConnectTimeout=5 git@github.com 2>&1)
    if string match -q '*successfully authenticated*' -- "$ssh_out"
        _ok "GitHub SSH auth works non-interactively"
    else
        _fail "GitHub SSH non-interactive auth failed: $ssh_out"
        set failures (math $failures + 1)
    end

    echo ""
    echo "=== Auth, containers & dotfiles ==="
    if command -q gh; and gh auth status >/dev/null 2>&1
        _ok "GitHub CLI (`gh`) authenticated"
    else
        _warn "GitHub CLI (`gh`) not authenticated — run `gh auth login`"
    end

    if command -q docker; and docker info >/dev/null 2>&1
        _ok "Docker / OrbStack daemon running"
    else
        _warn "Docker / OrbStack daemon not running (open OrbStack.app)"
    end

    if command -q chezmoi
        set -l drift (chezmoi status 2>/dev/null)
        if test -z "$drift"
            _ok "chezmoi clean (no drift)"
        else
            _warn "chezmoi has drift — run `chezmoi diff` to inspect"
        end
    end

    functions -e _ok _warn _fail

    echo ""
    if test $failures -eq 0
        echo "All checks passed."
        return 0
    else
        echo "$failures check(s) failed."
        return 1
    end
end
