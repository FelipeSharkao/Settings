# Adapted from oh-my-zsh git plugin
# Big thanks to the oh-my-zsh team and contributors
# https://github.com/ohmyzsh/ohmyzsh/blob/master/plugins/git/git.plugin.zsh
# https://github.com/ohmyzsh/ohmyzsh/blob/master/lib/git.zsh
# https://github.com/ohmyzsh/ohmyzsh/contributors

const NOT_GIT = "Not in a git repo"

# Outputs the name of the current branch
# Usage example: git pull origin (git_current_branch)
# Using '--quiet' with 'symbolic-ref' will not cause a fatal error (128) if
# it's not a symbolic ref, but in a Git repo.
def git_current_branch []: nothing -> string {
    let ref = git symbolic-ref --quiet HEAD | complete
    match $ref.exit_code {
        0   => $ref.stdout,
        128 => (error make NOT_GIT),
        _   => (
            try { git rev-parse --short HEAD e>/dev/null } catch { error make NOT_GIT }
        ),
    }
    | str replace -r "^refs/heads/" ""
    | str trim
}

# Get the default branch name from common branch names or fallback to remote HEAD
def git_main_branch []: nothing -> string {
    try { git rev-parse --git-dir o+e>/dev/null } catch { error make NOT_GIT }

    "refs/{heads,remotes/{origin,upstream}}/{main,trunk,mainline,default,stable,master}"
    | str expand
    | where { (git show-ref -q --verify $in | complete).exit_code == 0 }
    | each { split row / | last }
    | first
    # Fallback: try to get the default branch from remote HEAD symbolic refs
    | default {
        [origin upstream]
        | each { |remote|
            let ref = (git rev-parse --abbrev-ref ($remote)/HEAD | complete).stdout
            if $ref =~ $"^($remote)/" { $ref | str replace -r $"^($remote)/" "" }
        }
        | first
    }
    | default main
    | str trim
}

alias ga     = git add
alias gaa    = git add --all

alias gb     = git branch
alias gbD    = git branch --delete --force
alias gba    = git branch --all
alias gbd    = git branch --delete
alias gbm    = git branch --move
alias gbnm   = git branch --no-merged
alias gbr    = git branch --remotes

alias gcb    = git checkout -b
alias gcB    = git checkout -B
alias gcm    = git checkout (git_main_branch)
alias gco    = git checkout
alias gcor   = git checkout --recurse-submodules

alias gcp    = git cherry-pick
alias gcpa   = git cherry-pick --abort
alias gcpc   = git cherry-pick --continue

alias gc     = git commit --verbose
alias gca    = git commit --verbose --all

alias gcl    = git clone --recurse-submodules
alias gcls   = git clone --recurse-submodules --shallow-submodules --depth 1

alias gd     = git diff
alias gdup   = git diff @{upstream}

alias gf     = git fetch
alias gfa    = git fetch --all --tags --prune --jobs=10
alias gfo    = git fetch origin

alias gl     = git pull
alias gluc   = git pull upstream (git_current_branch)
alias glum   = git pull upstream (git_main_branch)

alias glod   = git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset"
alias glods  = git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset" --date=short
alias glol   = git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset"
alias glola  = git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset" --all
alias glols  = git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset" --stat
alias glon   = git log --no-merges --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset"

alias gm     = git merge
alias gma    = git merge --abort
alias gmc    = git merge --continue
alias gmc    = git merge --continue
alias gmff   = git merge --ff-only
alias gmom   = git merge origin/(git_main_branch)
alias gms    = git merge --squash

alias gp     = git push
alias gpf    = git push --force-with-lease --force-if-includes
alias gpsup  = git push --set-upstream origin (git_current_branch)
alias gpsupf = git push --set-upstream origin (git_current_branch) --force-with-lease --force-if-includes

alias gr     = git remote
alias gra    = git remote add
alias grmv   = git remote rename
alias grrm   = git remote remove
alias grset  = git remote set-url
alias grup   = git remote update

alias grb    = git rebase
alias grba   = git rebase --abort
alias grbc   = git rebase --continue
alias grbi   = git rebase --interactive
alias grbm   = git rebase (git_main_branch)
alias grbo   = git rebase --onto
alias grbs   = git rebase --skip

alias grev   = git revert
alias greva  = git revert --abort
alias grevc  = git revert --continue

alias grh    = git reset
alias grhh   = git reset --hard
alias grhk   = git reset --keep
alias grhs   = git reset --soft
alias groh   = git reset origin/(git_current_branch) --hard
alias gru    = git reset --

alias grm    = git rm
alias grmc   = git rm --cached

alias gsb    = git status --short --branch
alias gss    = git status --short
alias gst    = git status

alias gsh    = git show
alias gsps   = git show --pretty=short --show-signature

alias gsi    = git submodule init
alias gsu    = git submodule update

alias gsta   = git stash push
alias gstaa  = git stash apply
alias gstc   = git stash clear
alias gstd   = git stash drop
alias gstl   = git stash list
alias gstp   = git stash pop
alias gstu   = git stash push --include-untracked
