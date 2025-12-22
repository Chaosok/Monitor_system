class AddNotifyTriggerToMetrics < ActiveRecord::Migration[7.0]
  def up
    # 1. On crée une fonction qui envoie un signal appelé 'new_metric_event'
    execute <<-SQL
      CREATE OR REPLACE FUNCTION notify_metric_inserted()
      RETURNS trigger AS $$
      BEGIN
        PERFORM pg_notify('new_metric_event', NEW.id::text);
        RETURN NEW;
      END;
      $$ LANGUAGE plpgsql;
    SQL

    # 2. On attache cette fonction à la table metrics
    execute <<-SQL
      CREATE TRIGGER metric_after_insert
      AFTER INSERT ON metrics
      FOR EACH ROW
      EXECUTE FUNCTION notify_metric_inserted();
    SQL
  end

  def down
    execute "DROP TRIGGER IF EXISTS metric_after_insert ON metrics;"
    execute "DROP FUNCTION IF EXISTS notify_metric_inserted();"
  end
end