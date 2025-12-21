class DashboardsController < ApplicationController
  def index
    @metrics = Metric.order(created_at: :desc).limit(50).reverse
    
    respond_to do |format|
      format.html # Affiche la page normalement au début
      format.json { render json: @metrics } # Permet au JS de récupérer les données
    end
  end
end