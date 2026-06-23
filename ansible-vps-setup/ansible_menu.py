#!/usr/bin/env python3
import json
import os
import subprocess
import sys
import tempfile


def menu_select(options, prompt):
    """Display a numbered menu and return the selected options."""
    for index, option in enumerate(options, 1):
        print(f"{index}. {option}")
    selection = input(f"{prompt} ").strip()
    if not selection:
        return []

    selected = []
    for part in selection.split(","):
        part = part.strip()
        if not part.isdigit():
            print(f"Invalid input: {part}; ignoring it.")
            continue
        index = int(part)
        if 1 <= index <= len(options):
            selected.append(options[index - 1])
        else:
            print(f"Number outside the available range: {index}; ignoring it.")
    return selected


def parse_inventory_groups(inventory_file):
    """Return group names found in an INI-style inventory."""
    groups = []
    try:
        with open(inventory_file, encoding="utf-8") as inventory:
            for line in inventory:
                line = line.strip()
                if line.startswith("[") and line.endswith("]"):
                    group = line[1:-1]
                    if group:
                        groups.append(group)
    except OSError as error:
        print(f"Unable to read the inventory file: {error}")
    return groups


def get_extra_vars():
    """Prompt for extra variables in key=value form."""
    print("Enter extra variables as key=value. Submit an empty line to finish.")
    variables = {}
    while True:
        line = input().strip()
        if not line:
            break
        if "=" not in line:
            print("Invalid format; use key=value.")
            continue
        key, value = line.split("=", 1)
        variables[key.strip()] = value.strip()
    return variables


def build_playbook(hosts, roles):
    """Build the temporary playbook used by the menu."""
    lines = ["---", f"- hosts: {','.join(hosts)}", "  gather_facts: true", "  roles:"]
    lines.extend(f"    - {role}" for role in roles)
    return "\n".join(lines) + "\n"


def main():
    print("Welcome to the Ansible CLI menu.")
    inventory = input("Inventory path (default: inventory.ini): ").strip() or "inventory.ini"
    if not os.path.isfile(inventory):
        print(f"Inventory file not found: {inventory}")
        sys.exit(1)

    roles_dir = input("Roles directory (default: roles): ").strip() or "roles"
    if not os.path.isdir(roles_dir):
        print(f"Roles directory not found: {roles_dir}")
        sys.exit(1)

    roles = sorted(
        entry for entry in os.listdir(roles_dir)
        if os.path.isdir(os.path.join(roles_dir, entry))
    )
    if not roles:
        print(f"No roles found in {roles_dir}.")
        sys.exit(1)

    print("\nSelect roles:")
    selected_roles = menu_select(roles, "Roles (for example 1,2):")
    if not selected_roles:
        print("No roles selected; stopping.")
        sys.exit(1)

    groups = parse_inventory_groups(inventory)
    if groups:
        print("\nSelect target groups from the inventory:")
        selected_hosts = menu_select(groups, "Groups (for example 1,2):")
        if not selected_hosts:
            print("No groups selected; stopping.")
            sys.exit(1)
    else:
        value = input("No groups found. Enter comma-separated hosts or groups: ").strip()
        selected_hosts = [item.strip() for item in value.split(",") if item.strip()]
        if not selected_hosts:
            print("No hosts or groups supplied; stopping.")
            sys.exit(1)

    extra_vars = get_extra_vars()

    try:
        temporary = tempfile.NamedTemporaryFile(mode="w", delete=False, suffix=".yml")
        temporary.write(build_playbook(selected_hosts, selected_roles))
        temporary.close()
        playbook_path = temporary.name
        print(f"\nTemporary playbook created: {playbook_path}")
    except OSError as error:
        print(f"Unable to create the temporary playbook: {error}")
        sys.exit(1)

    command = ["ansible-playbook", "-i", inventory, playbook_path]
    environment = os.environ.copy()
    environment["ANSIBLE_ROLES_PATH"] = roles_dir
    if extra_vars:
        command += ["--extra-vars", json.dumps(extra_vars)]

    print("\nCommand to run:")
    print(f"ANSIBLE_ROLES_PATH={roles_dir} {' '.join(command)}")
    if input("Run now? (y/N): ").strip().lower() != "y":
        print("Stopped.")
        sys.exit(0)

    result = subprocess.call(command, env=environment)
    if result != 0:
        print(f"ansible-playbook returned {result}")
        sys.exit(result)

    try:
        os.remove(playbook_path)
    except OSError:
        pass
    print("Done.")


if __name__ == "__main__":
    main()

