require 'faraday'
require 'json'
require 'cgi'

class ApiScryfallClient
  def card_by_name(card_name)
    response = Faraday.get("https://api.scryfall.com/cards/named?exact=#{CGI.escape(card_name)}")
    return JSON.parse(response.body) if response.success?

    $stderr.puts "[fetch_scryfall_data] #{card_name} => not found"
    error = JSON.parse(response.body)
    card_error_data = { error: error["details"] || error["type"] || "Unknown Scryfall error (HTTP #{response.status})" }
    $stderr.puts "[fetch_scryfall_data] #{card_name} => #{card_error_data}"
    card_error_data
  end
end
