# String Library Functions

String manipulation utilities for POSIX shell scripts.

## Functions

### [`basename.sh`](basename.sh)

Extract filename from path.

**Usage:**

```sh
name=$(basename "/path/to/file.txt")
# Returns: file.txt
```

### [`dirname.sh`](dirname.sh)

Extract directory from path.

**Usage:**

```sh
dir=$(dirname "/path/to/file.txt")
# Returns: /path/to
```

### [`get_ext.sh`](get_ext.sh)

Extract file extension.

**Usage:**

```sh
ext=$(get_ext "file.txt")
# Returns: txt
```

### [`remove_ext.sh`](remove_ext.sh)

Remove file extension.

**Usage:**

```sh
name=$(remove_ext "file.txt")
# Returns: file
```

### [`to_lower.sh`](to_lower.sh)

Convert string to lowercase.

**Usage:**

```sh
lower=$(to_lower "HELLO")
# Returns: hello
```

### [`to_upper.sh`](to_upper.sh)

Convert string to uppercase.

**Usage:**

```sh
upper=$(to_upper "hello")
# Returns: HELLO
```

## Examples

```sh
#!/bin/sh
. installers/git/lib/string/_loader.sh

file="/path/to/backup_2026.tar.gz"

dir=$(dirname "${file}")          # /path/to
name=$(basename "${file}")        # backup_2026.tar.gz
base=$(remove_ext "${name}")      # backup_2026.tar
ext=$(get_ext "${name}")          # gz

echo "Directory: ${dir}"
echo "Filename: ${name}"
echo "Base: ${base}"
echo "Extension: ${ext}"

# Case conversion
upper=$(to_upper "hello")         # HELLO
lower=$(to_lower "WORLD")         # world
```
