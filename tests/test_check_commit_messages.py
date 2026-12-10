"""The commit message check: what it refuses, what it lets through, and its two hooks."""

import os
import subprocess
import sys
from pathlib import Path

import pytest

TOOL = Path(__file__).resolve().parents[1] / "tools" / "check_commit_messages.py"
sys.path.insert(0, str(TOOL.parent))
from check_commit_messages import banned_identity, banned_lines  # noqa: E402

# Each line as the tools write it. Built in pieces so no file line reads as the real thing.
CO = "Co-Authored-By: "
REFUSED = [
    CO + "Claude Sonnet 5.5 <noreply@anthropic.com>",
    "Co-authored-by: " + "Claude Opus 5.5 <noreply@anthropic.com>",  # as GitHub's squash writes it
    CO + "Claude <noreply@anthropic.com>",
    CO + "Claude Fable 5.2 <someone@example.org>",
    CO + "Claude <81847+claude@users.noreply.github.com>",
    CO + "claude[bot] <1+claude[bot]@users.noreply.github.com>",
    "\U0001F916 " + "Generated with [Claude Code](https://claude.com/claude-code)",
    "Generated " + "with Claude Code",
]
ALLOWED = [
    CO + "Claude Dupont <claude.dupont@example.fr>",  # a person
    CO + "Jean-Claude Martin <jcm@example.fr>",
    CO + "A Person <a.person@anthropic.com>",
    "Merge branch 'main' into claude/motor-running-agreements",
    "The check refuses lines that say a commit was generated with Claude Code.",
    "A second reader of our own (Claude Opus) read the changes.",
]


@pytest.mark.parametrize("line", REFUSED)
def test_refused_lines(line):
    assert banned_lines(f"Subject\r\n\r\nBody.\r\n\r\n{line}\r\n") == [line]


@pytest.mark.parametrize("line", ALLOWED)
def test_allowed_lines(line):
    assert banned_lines(f"Subject\n\nBody.\n\n{line}\n") == []


def test_identities():
    assert banned_identity("Claude", "noreply@anthropic.com")
    assert banned_identity("claude[bot]", "1+claude[bot]@users.noreply.github.com")
    assert not banned_identity("Claude Dupont", "claude.dupont@example.fr")
    assert not banned_identity("GitHub", "noreply@github.com")


@pytest.fixture
def clone(tmp_path):
    """A clone with a remote, no settings from the machine it runs on, and the hooks installed."""
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    env.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1",
               GIT_AUTHOR_NAME="A", GIT_AUTHOR_EMAIL="a@example.org",
               GIT_COMMITTER_NAME="A", GIT_COMMITTER_EMAIL="a@example.org")

    def run(*args, cwd=tmp_path / "work", **extra):
        return subprocess.run(args, cwd=cwd, env={**env, **extra}, capture_output=True, text=True)

    for args in (("git", "init", "-q", "--bare", "remote.git"), ("git", "clone", "-q", "remote.git", "work")):
        assert run(*args, cwd=tmp_path).returncode == 0
    assert run(sys.executable, str(TOOL), "--install").returncode == 0
    assert run("git", "commit", "-q", "--allow-empty", "-m", "First").returncode == 0
    assert run("git", "push", "-q", "origin", "HEAD:main").returncode == 0
    return run


def test_commit_hook(clone):
    refused = clone("git", "commit", "--allow-empty", "-m", "Second", "-m", REFUSED[0])
    assert refused.returncode != 0 and "Refused" in refused.stderr
    named = clone("git", "commit", "--allow-empty", "-m", "Second",
                  GIT_AUTHOR_NAME="Claude", GIT_AUTHOR_EMAIL="noreply@anthropic.com")
    assert named.returncode != 0 and "author" in named.stderr
    assert clone("git", "commit", "--allow-empty", "-m", "Second", "-m", ALLOWED[0]).returncode == 0


def test_commit_hook_covers_other_worktrees(clone, tmp_path):
    assert clone("git", "worktree", "add", "-q", "-b", "side", str(tmp_path / "side")).returncode == 0
    refused = clone("git", "commit", "--allow-empty", "-m", "Side", "-m", REFUSED[0], cwd=tmp_path / "side")
    assert refused.returncode != 0 and "Refused" in refused.stderr


def test_push_hook_and_range(clone):
    assert clone("git", "commit", "-q", "--no-verify", "--allow-empty", "-m", "Slipped", "-m", REFUSED[0]).returncode == 0
    pushed = clone("git", "push", "origin", "HEAD:main")
    assert pushed.returncode != 0 and "Refused" in pushed.stderr
    assert clone(sys.executable, str(TOOL), "--commits", "origin/main..HEAD").returncode == 1
    assert clone(sys.executable, str(TOOL), "--commits", "origin/main").returncode == 0


def test_push_of_old_history_is_left_alone(clone):
    """A commit the remote already has does not stop a later push or a new branch."""
    assert clone("git", "commit", "-q", "--no-verify", "--allow-empty", "-m", "Old", "-m", REFUSED[0]).returncode == 0
    assert clone("git", "push", "-q", "--no-verify", "origin", "HEAD:main").returncode == 0
    assert clone("git", "commit", "-q", "--allow-empty", "-m", "New").returncode == 0
    assert clone("git", "push", "-q", "origin", "HEAD:main").returncode == 0
    assert clone("git", "push", "-q", "origin", "HEAD:refs/heads/branch").returncode == 0


def test_pull_request_words(clone):
    clean = clone(sys.executable, str(TOOL), "--text-env", "PR_TITLE", "PR_BODY", PR_TITLE="A rule", PR_BODY="Words.")
    assert clean.returncode == 0
    marked = clone(sys.executable, str(TOOL), "--text-env", "PR_BODY", PR_BODY="Words.\n\n" + REFUSED[6])
    assert marked.returncode == 1 and "PR_BODY" in marked.stderr


def test_install_leaves_another_hook(clone, tmp_path):
    hook = tmp_path / "work" / ".git" / "hooks" / "commit-msg"
    hook.write_text("#!/bin/sh\nexit 0\n")
    again = clone(sys.executable, str(TOOL), "--install")
    assert again.returncode == 1 and hook.read_text() == "#!/bin/sh\nexit 0\n"
