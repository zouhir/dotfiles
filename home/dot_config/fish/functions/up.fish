function up --description 'Update dotfiles, Homebrew packages, CLI tools and editor plugins'
    chezmoi update
    or return

    if test -d ~/Projects/skills
        git -C ~/Projects/skills pull --ff-only
        and make -C ~/Projects/skills link
    end

    brew update
    and brew upgrade
    or return

    mise self-update -y
    mise upgrade
    nvim --headless '+Lazy! sync' +qa
    echo
end
