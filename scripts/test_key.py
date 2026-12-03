"""Setup check for LiteLLM access: list the models the key can use, or make one call and print token usage.

    python scripts/test_key.py --list   models available to your key
    python scripts/test_key.py          one call to LITELLM_MODEL, prints the reply and token counts

Standalone on purpose: the seminar code itself lives in the notebooks.
"""
import argparse
from pathlib import Path

from dotenv import dotenv_values
from langchain_openai import ChatOpenAI
from openai import OpenAI

ENV_FILE = Path(__file__).resolve().parents[1] / ".env"


def setting(name: str) -> str:
    """Read one setting from .env; raise naming it if missing or still a placeholder."""
    if not ENV_FILE.exists():
        raise FileNotFoundError(f"No {ENV_FILE}. Copy .env.example to .env and fill it in.")
    values = dotenv_values(ENV_FILE)
    if name not in values:
        raise KeyError(f"{name} is missing from {ENV_FILE}.")
    value = (values[name] or "").strip()
    if not value or value.startswith("<INSERT"):
        raise ValueError(f"{name} is still a placeholder in {ENV_FILE}.")
    return value


def list_models() -> None:
    """Print the model ids the LiteLLM proxy offers to this key."""
    client = OpenAI(base_url=setting("LITELLM_BASE_URL"), api_key=setting("LITELLM_API_KEY"))
    for model in sorted(m.id for m in client.models.list()):
        print(model)


def test_call() -> None:
    """Send one short prompt and print the reply, the model, and the token usage."""
    model = ChatOpenAI(
        model=setting("LITELLM_MODEL"),
        base_url=setting("LITELLM_BASE_URL"),
        api_key=setting("LITELLM_API_KEY"),
        stream_usage=True,
    )
    reply = model.invoke("In one sentence, what is a token in a language model?")
    print(f"model: {model.model_name}")
    print(f"reply: {reply.content}")
    print(f"usage: {reply.usage_metadata}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--list", action="store_true", help="list the models your key can use")
    args = parser.parse_args()
    if args.list:
        list_models()
    else:
        test_call()
