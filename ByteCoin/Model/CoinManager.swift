//
//  CoinManager.swift
//  ByteCoin
//
//

import Foundation

// MARK: - Protocol
protocol CoinManagerDelegate {
    func didUpdateCoinPrice(_ price: String, currency: String)
    func didFailWithError(_ error: Error)
}

struct CoinManager {
    
    var delegate: CoinManagerDelegate?
    
    let baseURL = "https://api.coingecko.com/api/v3/simple/price?ids=bitcoin&vs_currencies="
    
    let currencyArray = [
        "AUD","BRL","CAD","CNY","EUR","GBP","HKD","IDR","ILS",
        "INR","JPY","MXN","NOK","NZD","PLN","RON","RUB","SEK",
        "SGD","USD","ZAR"
    ]
    
    func getCoinPrice(for currency: String) {
        let urlString = baseURL + currency.lowercased()
        
        if let url = URL(string: urlString) {
            let session = URLSession(configuration: .default)
            
            let task = session.dataTask(with: url) { data, response, error in
                if let error = error {
                    delegate?.didFailWithError(error)
                    return
                }
                
                if let safeData = data {
                    if let price = self.parseJSON(safeData, for: currency.lowercased()) {
                        let priceString = String(format: "%.2f", price)
                        delegate?.didUpdateCoinPrice(priceString, currency: currency)
                    }
                }
            }
            task.resume()
        }
    }

    func parseJSON(_ data: Data, for currency: String) -> Double? {
        let decoder = JSONDecoder()
        do {
            let decodedData = try decoder.decode(CoinData.self, from: data)
            if let price = decodedData.bitcoin[currency] {
                return price
            } else {
                print("Currency not found in response.")
                return nil
            }
        } catch {
            delegate?.didFailWithError(error)
            return nil
        }
    }
}
