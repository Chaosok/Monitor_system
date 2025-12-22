namespace :monitor do
  desc "Écoute les notifications PostgreSQL en temps réel"
  task listen: :environment do
    puts " Écouteur temps réel activé (LISTEN new_metric_event)..."
    trap('INT') { puts "\n Arrêt de l'écouteur..."; exit }
    
    # On récupère la connexion brute du driver 'pg'
    connection = ActiveRecord::Base.connection.raw_connection
    
    begin
      # IMPORTANT : On utilise .exec (méthode native de la gem pg)
      connection.exec("LISTEN new_metric_event")

      loop do
        # Cette méthode attend qu'un signal NOTIFY arrive
        connection.wait_for_notify do |channel, pid, metric_id|
          # On repasse dans Rails pour trouver la donnée
          metric = Metric.find(metric_id)
          puts " Signal reçu ! [#{metric.hostname}] CPU: #{metric.cpu_usage}%"

          # Alerte Discord
          if metric.cpu_usage > 90.0
            puts " Envoi de l'alerte Discord..."
            DiscordNotifier.send_alert(metric)
          end
        end
      end
    ensure
      # On nettoie la connexion en arrêtant l'écoute
      connection.exec("UNLISTEN new_metric_event")
    end
  end
end