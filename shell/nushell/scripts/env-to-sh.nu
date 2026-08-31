use std/config env-conversions

# Prints the environment variables record from the input as a POSIX script that sets the same environment
export def main []: record -> string {
    let conversions = env-conversions | merge $env.ENV_CONVERSIONS

    $in | items {|k, v|
        let conversion = $conversions
            | get -o --ignore-case $k
            | default {to_string: { |v| $v | default_to_string }}
        let str = do $conversion.to_string $v
        if $str != null { $"export ($k)=($str | quote-shell)\n" }
    } | str join
}

def default_to_string []: any -> string {
    let input = $in
    if $input == null { return }
    match ($input | describe -d).type {
        "record" | "list" | "closure" | "range" => null,
        "binary" => { $input | decode },
        _        => { $input | into string }
    }
}

def quote-shell []: string -> string {
    $"'($in | str replace -a "'" "'\\''")'"
}
