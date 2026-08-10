require 'anthropic'
require 'json'
require_relative '../inputs/card_name_input'

class CheckInventoryTool < Anthropic::BaseTool
  doc "Checks if a card name exists in the user's owned ManaBox collection. Returns owned: true/false."
  input_schema CardNameInput

  def initialize(owned_cards)
    @owned_cards = owned_cards
  end

  def call(input)
    owned = @owned_cards.any? { |c| c.downcase == input.card_name.downcase }
    $stderr.puts "[check_inventory] #{input.card_name} => owned=#{owned}"
    { owned: owned, message: owned ? "You own this card." : "NOT in inventory." }.to_json
  end
end
