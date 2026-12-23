"""Minimal Google Antigravity SDK starter agent using GEMINI_API_KEY."""

import asyncio

from google.antigravity import Agent, LocalAgentConfig


async def main() -> None:
    """Run a single chat turn against the default Gemini model."""
    config = LocalAgentConfig()  # Automatically reads GEMINI_API_KEY
    async with Agent(config) as agent:
        response = await agent.chat("Hello!")
        print(await response.text())


if __name__ == "__main__":
    asyncio.run(main())
