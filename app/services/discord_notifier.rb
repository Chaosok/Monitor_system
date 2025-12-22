require 'net/http'
require 'json'

class DiscordNotifier
  WEBHOOK_URL = "https://discord.com/api/webhooks/1452461975983489025/4s4xlHhicfS3Z6dYK2GJBv0dS7YvflDcUWy8_QStYmcgzL5aTJrKpLj4YWghQcUOuKUI"

  def self.send_alert(metric)
    return if WEBHOOK_URL.include?("TON_URL") || WEBHOOK_URL.strip.empty?

    uri = URI(WEBHOOK_URL)
    message = {
      content: "!!!! **ALERTE SURCHARGE** sur le serveur **#{metric.hostname}** !",
      embeds: [{
        title: "Métriques Critiques",
        color: 15158332, # Rouge
        fields: [
          { name: "CPU", value: "#{metric.cpu_usage}%", inline: true },
          { name: "RAM", value: "#{metric.ram_usage}%", inline: true }
        ],
        footer: { text: "Signalé à #{metric.created_at.strftime('%H:%M:%S')}" }
      }]
    }

    Net::HTTP.post(uri, message.to_json, { "Content-Type" => "application/json" })
  end
end