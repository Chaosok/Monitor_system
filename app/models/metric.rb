class Metric < ApplicationRecord
  # Empêche d'enregistrer des valeurs impossibles
  validates :cpu_usage, inclusion: { in: 0..100 }
  validates :ram_usage, inclusion: { in: 0..100 }
end