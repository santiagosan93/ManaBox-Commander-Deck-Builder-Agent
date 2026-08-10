class EmptyInventoryInput < Anthropic::BaseModel
  # For some reason Claude can't tell the difference between tools
  # if this class is not defined.
end
