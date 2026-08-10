require 'json'
require 'csv'
require_relative '../inputs/scryfall_card_name_input.rb'
require_relative '../api_scryfall_client'
require_relative '../parsers/scryfall_card_serializer'
# require "pry-byebug"

SCRYFALL_CACHE_FILE = "scryfall_cache.csv"

class FetchScryfallDataTool < Anthropic::BaseTool
  doc "Gets type line, color identity, and Commander legality for a card from Scryfall."
  input_schema ScryfallCardNameInput

  def call(input)
    @cache = load_cache
    @client = ApiScryfallClient.new
    card_name = input.card_name
    fetch_from_cache(card_name) || fetch_from_scryfall(card_name)
  end

  def fetch_from_scryfall(card_name)
    result = @client.card_by_name(card_name)

    if result[:error].nil?
      write_cache_to_csv(result)
      write_cache_to_memory(result)

      $stderr.puts "[fetch_scryfall_data] #{card_name} => #{result["type_line"]}, colors=#{result["colors"]}, commander_legal=#{result.dig("legalities", "commander")}"
    end

    result.to_json
  end

  def fetch_from_cache(card_name)
    cached_card = card_from_cache(card_name)
    return false if cached_card.nil?

    $stderr.puts "[fetch_scryfall_data] #{card_name} => cache hit"
    cached_card.to_json
  end

  def card_from_cache(card_name)
    @cache[card_name.downcase]
  end

  private

  def load_cache
    return {} unless File.exist?(SCRYFALL_CACHE_FILE)
    {}.tap do |cache|
      CSV.foreach(SCRYFALL_CACHE_FILE, headers: true) do |row|
        cache[row["name"].downcase] = row.to_h
      end
    end
  end

  def write_cache_to_csv(result)
    write_headers = !File.exist?(SCRYFALL_CACHE_FILE)
    CSV.open(SCRYFALL_CACHE_FILE, "a") do |csv|
      csv << ScryfallCardHeaders.from(result) if write_headers
      csv << ScryfallCardRow.from(result)
    end
  end

  def write_cache_to_memory(result)
    @cache[result["name"].downcase] = result
  end
end
