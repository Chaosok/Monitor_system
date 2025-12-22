class Metric < ApplicationRecord
  # Empêche d'enregistrer des valeurs impossibles
  validates :cpu_usage, inclusion: { in: 0..100 }
  validates :ram_usage, inclusion: { in: 0..100 }

  after_create :check_thresholds

  private

  def check_thresholds
    # On affiche dans le terminal Rails pour débugger
    puts "DEBUG: Vérification CPU #{cpu_usage}% pour le serveur #{hostname}"
    
    if cpu_usage > 90.0
      puts "DEBUG: Seuil dépassé ! Envoi à Discord..."
      DiscordNotifier.send_alert(self)
    end
  end

end