#!/bin/sh
case $2 in
major)
    type=major
    ;;
incompatibilities)
    type=incompatibilities
    ;;
*)
    type=minor
    ;;
esac

# Get the git base directory

# Ensure the file ends with a newline
gitdir=$(git rev-parse --show-toplevel)

# Base filename
basefilename="$gitdir/doc/news/changes/$type/$(date "+%Y%m%d")LucaHeltai"
filename="$basefilename"

# Check if file exists and find next available suffix
if [ -f "$filename" ]; then
    # Try lowercase letters a-z
    for suffix in {a..z}; do
        filename="$basefilename-$suffix"
        if [ ! -f "$filename" ]; then
            break
        fi
    done
fi

# Wordwrap the message at column 80
message_wrapped=$(echo "$1" | fold -s -w 80)

echo Writing to $filename
message="$message_wrapped
<br>
(Luca Heltai, $(date "+%Y/%m/%d"))"

echo "$message" > "$filename"
git add "$filename"
