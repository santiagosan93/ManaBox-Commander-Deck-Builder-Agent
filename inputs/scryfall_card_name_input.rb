class ScryfallCardNameInput < Anthropic::BaseModel
  required :card_name, String, doc: "The exact name of the Magic: The Gathering card"
end
