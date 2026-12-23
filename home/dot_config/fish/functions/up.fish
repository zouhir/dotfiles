function up --description 'Update dotfiles, Homebrew packages, CLI tools and editor plugins'
    chezmoi update
    or return

    brew update
    and brew upgrade
    or return

    mise self-update -y
    mise upgrade
    mise reshim
    nvim --headless '+Lazy! sync' +qa
    echo
end
