import asyncio
import json
from providers.perplexity_research import research


async def main():
    query = "What are common frameworks for burnout?"
    print("Query:\n", query)
    result = await research(query)
    print("\nPerplexity structured result:\n")
    print(json.dumps(result, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    asyncio.run(main())
