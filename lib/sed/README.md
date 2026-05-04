# Sed Library Functions

Cross-platform sed operations with GNU/BSD compatibility.

## Functions

### [`has_gnu_sed.sh`](has_gnu_sed.sh)

Detect if GNU sed is available (vs BSD sed).

**Usage:**

```sh
if has_gnu_sed; then
    # Using GNU sed
else
    # Using BSD sed
fi
```

### [`sed_inplace.sh`](sed_inplace.sh)

In-place file editing with cross-platform compatibility.

**Usage:**

```sh
sed_inplace 's/old/new/g' file.txt
```

**Platform aware:** Uses `-i` for GNU, `-i ''` for BSD

### [`sed_delete.sh`](sed_delete.sh)

Delete lines matching pattern.

**Usage:**

```sh
sed_delete '/pattern/' file.txt
# Or: sed_delete 'pattern' file.txt
```

### [`sed_delete_block.sh`](sed_delete_block.sh)

Delete block of lines between patterns.

**Usage:**

```sh
sed_delete_block '/START/,/END/' file.txt
```

## Examples

### Cross-Platform Replacement

```sh
#!/bin/sh
. installers/git/lib/sed/_loader.sh

# Works on both GNU and BSD systems
sed_inplace 's/foo/bar/g' config.txt
```

### Delete Lines

```sh
sed_delete '^#' file.txt         # Delete comments
sed_delete '^$' file.txt          # Delete empty lines
```

### Delete Blocks

```sh
sed_delete_block '# START' '# END' file.txt
# Deletes everything between markers
```

## Platform Differences

### GNU sed

```sh
sed -i 's/old/new/' file    # In-place edit
```

### BSD sed (macOS)

```sh
sed -i '' 's/old/new/' file  # Requires empty string
```

These functions handle the differences automatically.
