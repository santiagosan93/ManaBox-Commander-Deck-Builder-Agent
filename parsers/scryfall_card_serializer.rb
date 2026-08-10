class ScryfallCardHeaders
  def self.from(card_data)
    card_data.keys
  end
end

class ScryfallCardRow
  def self.from(card_data)
    card_data.values.map do |value|
      value.is_a?(Hash) || value.is_a?(Array) ? value.to_json : value
    end
  end
end
