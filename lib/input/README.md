# Input Library Functions

User input functions for prompts, yes/no questions, and menu selections.

## Functions

### [`prompt.sh`](prompt.sh)

Simple text prompt with optional default value.

**Usage:**

```sh
prompt "varname" "Enter value" "default"
echo "You entered: ${varname}"
```

### [`prompt_yn.sh`](prompt_yn.sh)

Yes/No question with configurable default.

**Usage:**

```sh
if prompt_yn "Continue?" "y"; then
    echo "Continuing..."
fi
```

**Returns:** 0 for yes, 1 for no

### [`prompt_choice.sh`](prompt_choice.sh)

Numbered menu selection from list of options.

**Usage:**

```sh
choice=$(prompt_choice "Select option:" "Option 1" "Option 2" "Option 3")
echo "Selected option ${choice}"
```

## Examples

### Basic Prompt

```sh
prompt "username" "Enter username" "admin"
prompt "email" "Enter email"
```

### Confirmation

```sh
if prompt_yn "Delete file?" "n"; then
    rm file.txt
fi
```

### Menu Selection

```sh
mode=$(prompt_choice "Select mode:" "Development" "Production" "Testing")
case "${mode}" in
    1) echo "Development mode" ;;
    2) echo "Production mode" ;;
    3) echo "Testing mode" ;;
esac
```
