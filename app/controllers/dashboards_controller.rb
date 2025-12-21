class DashboardsController < ApplicationController
  def index
    # On récupère les 50 dernières mesures, triées par date
    @metrics = Metric.order(created_at: :desc).limit(50)
    
    # On prépare les données pour le graphique (Tableaux pour JavaScript)
    @labels = @metrics.pluck(:created_at).map { |t| t.strftime("%H:%M:%S") }.reverse
    @cpu_data = @metrics.pluck(:cpu_usage).reverse
    
    # (Si vous n'avez pas encore fait la RAM, ça renverra des 0.0, c'est pas grave)
    @ram_data = @metrics.pluck(:ram_usage).reverse
  end
end