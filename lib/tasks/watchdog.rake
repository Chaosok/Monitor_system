namespace :monitor do
  desc "Surveille les métriques insérées par l'agent C"
  task watchdog: :environment do
    puts " Chien de garde activé... Surveillance des alertes Discord."
    last_id = Metric.maximum(:id) || 0

    loop do
      # On cherche les nouvelles métriques arrivées depuis la dernière vérification
      new_metrics = Metric.where("id > ?", last_id).order(:id)

      new_metrics.each do |metric|
        puts "**! Analyse : CPU #{metric.cpu_usage}% (ID: #{metric.id})"
        
        if metric.cpu_usage > 90.0
          puts "=> SEUIL DÉPASSÉ ! Envoi à Discord..."
          DiscordNotifier.send_alert(metric)
        end
        
        last_id = metric.id
      end

      sleep 5 # On attend 5 secondes avant la prochaine vérification
    end
  end
end