# List Library Functions

POSIX-compliant list operations using colon-separated strings (alternative to arrays).

## Functions

### [`list_add.sh`](list_add.sh)

Add item to list.

**Usage:**

```sh
list=$(list_add "${list}" "item")
```

### [`list_contains.sh`](list_contains.sh)

Check if list contains item.

**Usage:**

```sh
if list_contains "${list}" "item"; then
    echo "Found"
fi
```

### [`list_count.sh`](list_count.sh)

Count items in list.

**Usage:**

```sh
count=$(list_count "${list}")
```

### [`list_env_vars.sh`](list_env_vars.sh)

List all environment variables from .env file.

**Usage:**

```sh
vars=$(list_env_vars)
```

### [`list_iterate.sh`](list_iterate.sh)

Iterate over list items.

**Usage:**

```sh
list_iterate "${list}" | while read -r item; do
    echo "Item: ${item}"
done
```

## Examples

```sh
# Build list
list=""
list=$(list_add "${list}" "apple")
list=$(list_add "${list}" "banana")

# Check contents
if list_contains "${list}" "apple"; then
    echo "Has apple"
fi

# Count items
count=$(list_count "${list}")

# Iterate
list_iterate "${list}" | while read -r item; do
    process "${item}"
done
```
