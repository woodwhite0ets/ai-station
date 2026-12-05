# Standard Agent Workflow Entrypoint
set shell := ["bash", "-euo", "pipefail", "-c"]

default:
    @just --list

status:
    git status -sb

check:
    # Replace with your project's real test / lint / build command
    echo "Run project checks here"

up:
    # Replace with your project's on-demand dev server command
    echo "Start ephemeral dev server here"
