<<<<<<< HEAD
# MTG Agent

An AI-powered Magic: The Gathering Commander deckbuilder that searches your ManaBox collection using Claude.

## Prerequisites

Install the required gems:

```bash
gem install anthropic faraday
```

Export your ManaBox collection as a CSV and save it as `Manabox_Collection.csv` (default manabox export name) in this directory.

Set your Anthropic API key:

```bash
export ANTHROPIC_API_KEY="your-api-key-here"
```

## Usage

```bash
ruby agent.rb "your prompt here"
```

### Examples

```bash
ruby agent.rb "Find an artifact-themed commander in my inventory and build a 100-card deck."
```

```bash
ruby agent.rb "Build a green ramp deck using a legendary creature I own."
```

```bash
ruby agent.rb "Suggest a budget Golgari (black/green) commander deck from my collection."
```

## Files

- `agent.rb` — Main entry point; runs the AI agent with your prompt
- `mana_box_parser.rb` — Parses your ManaBox CSV export into a card list
- `tools` — Tools for inventory lookup and Scryfall card data
- `manabox_export.csv` — Your ManaBox collection export (you provide this)
=======
# ManaBox-Commander-Deck-Builder-Agent
Claude Agent that builds a commander deck from your ManaBox collection
>>>>>>> origin/main
