require 'csv'

class ManaBoxParser
  def self.extract_collection(file_path)
    collection = []
    
    CSV.foreach(file_path, headers: true, header_converters: :symbol) do |row|
      # Adjust header symbols if your ManaBox export uses different casing
      card_name = row[:name] || row[:card_name]
      quantity  = (row[:quantity] || 1).to_i
      
      collection << card_name if card_name && quantity > 0
    end
    
    collection.uniq
  end
end
