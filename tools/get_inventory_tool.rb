require 'json'
require_relative '../inputs/empty_inventory_input'

class GetInventoryTool < Anthropic::BaseTool
  doc "Returns the full list of card names in the user's ManaBox collection. Call this once to get all owned cards instead of checking cards one by one."
  input_schema EmptyInventoryInput

  def initialize(owned_cards)
    @owned_cards = owned_cards
    super()
  end

  def call(input = nil)
    $stderr.puts "[get_inventory] returning #{@owned_cards.size} cards"
    { cards: @owned_cards }.to_json
  end
end
