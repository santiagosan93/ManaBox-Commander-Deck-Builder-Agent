require 'dotenv/load'
require 'anthropic'
require_relative 'mana_box_parser'
require_relative 'tools/check_inventory_tool'
require_relative 'tools/get_inventory_tool'
require_relative 'tools/fetch_scryfall_data_tool'
# require_relative "inputs/card_name_input"
# require_relative "inputs/empty_inventory_input"
require "pry-byebug"

client = Anthropic::Client.new

SYSTEM_PROMPT = <<~TEXT
  You are an expert Magic: The Gathering deck building assistant specializing in the Commander (EDH) format.
  Your task is to build a cohesive, tournament-legal 100-card Commander deck based on the user's prompt.
  
  CRITICAL RULES FOR DECKBUILDING:
  1. Call `get_inventory` ONCE at the start of your thinking process to parse the user's entire collection.
  2. Prioritize cards found in the user's collection to save them money. 
  3. If you suggest crucial deck components NOT in their collection, fetch data using `fetch_scryfall_data` to ensure accurate color identity and format legality.
  4. Ensure the entire deck strictly adheres to your Commander's color identity.

  MANDATORY DECK RATIO BREAKDOWN:
  The final deck list must total exactly 100 cards (including the Commander) and closely follow this statistical distribution:
  - Lands: ~36-38 cards
  - Mana Ramp: ~10-12 cards (accelerators, rocks, dorks)
  - Card Draw/Advantage: ~10 cards (continuous engines favored over cantrips)
  - Targeted Interaction/Removal: ~10-12 cards (flexible, instant-speed, targeting various permanent types)
  - Board Wipes: ~2-4 cards
  - Core Strategy/Theme/Win-Cons: Remaining slots (~25-30 cards tailored to the Commander)

  OUTPUT FORMAT REQUIREMENT:
  You must format your final response entirely in clean, readable Markdown. Structure it with these exact headers:
  - # Deck Name & Selected Commander
  - ## Deck Strategy Overview
  - ## Card Distribution Analytics (Provide a short bulleted text summary of how your numbers hit the requested ratios)
  - ## Complete 100-Card Decklist
    * Group the list logically by card type (Creatures, Sorceries, Instants, Artifacts, Enchantments, Lands).
    * Clearly mark whether each card is "[Owned]" or "[Suggested]" based on your inventory search.
  - ## Key Synergies & Recommendations
TEXT

# 1. Load collection and tools
owned_cards = ManaBoxParser.extract_collection("ManaBox_Collection.csv")

# 2. Initialize the official Anthropic client (reads ANTHROPIC_API_KEY from ENV)
client = Anthropic::Client.new

# 3. Run the tool-calling agent loop via the SDK's built-in tool runner
prompt = ARGV[0] || abort("Usage: ruby agent.rb \"your prompt here\"")

runner = client.beta.messages.tool_runner(
  model: "claude-opus-5",
  max_tokens: 16000,
  system: SYSTEM_PROMPT,
  tools: [
    GetInventoryTool.new(owned_cards),
    CheckInventoryTool.new(owned_cards),
    FetchScryfallDataTool.new
  ],
  messages: [{ role: "user", content: prompt }]
)
# 

# # Manual Testing
# get_inventory = GetInventoryTool.new(owned_cards)
# scryfall = FetchScryfallDataTool.new
# check_inventory = CheckInventoryTool.new(owned_cards)
# card_name_input = CardNameInput.new(card_name: "Command Tower")
# empty_inventory_input = EmptyInventoryInput.new

# get_inventory.call(empty_inventory_input)
# scryfall.call(card_name_input)
# check_inventory.call(card_name_input)


# 3. Process the entire conversation loop
all_messages = runner.run_until_finished

# 4. Extract text from the last message block
all_messages.each { |msg| puts msg.content }
last_message = all_messages.last
final_markdown_content = ""

if last_message.respond_to?(:content)
  if last_message.content.is_a?(Array)
    # Extracts text chunks if the block contains tool calls + text blocks mix
    message = last_message.content.detect {|c| c.is_a?(Anthropic::Models::Beta::BetaTextBlock)}
    final_markdown_content = message&.text
  else
    puts "Something went wrong with the last message extraction"
    puts "Please check the integrity of the last message"
  end
else
  final_markdown_content = last_message.content.to_s
end

# Print to console for immediate visibility
p "Finnal Markdown Content"
p final_markdown_content

# 5. Export the Markdown file with today's date
today_date = Date.today.strftime("%Y-%m-%d")
filename = "deck_suggestions/#{today_date}_deck_suggestion.md"

File.open(filename, "w") do |file|
  file.write(final_markdown_content)
end

$stderr.puts "\n Success: Deck suggestion saved cleanly to #{filename}"

