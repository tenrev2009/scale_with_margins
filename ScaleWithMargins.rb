# ScaleWithMargins.rb
require 'sketchup.rb'

module ScaleWithMargins
  PLUGIN_ROOT = File.join(__dir__, 'ScaleWithMargins')
  ICON_PATH   = File.join(PLUGIN_ROOT, 'icons', 'scale_with_margins.png')

  # Initialisation unique
  @init ||= begin
    cmd = UI::Command.new("Scale With Margins") { activate }
    cmd.small_icon      = ICON_PATH
    cmd.large_icon      = ICON_PATH
    cmd.tooltip         = "Scale With Margins"
    cmd.status_bar_text = "Redimensionner un groupe en conservant des marges"
    UI.menu("Extensions").add_item(cmd)
    UI::Toolbar.new("ScaleWithMargins").tap { |tb| tb.add_item(cmd); tb.show }
    true
  end

  def self.activate
    model = Sketchup.active_model
    sel   = model.selection.to_a

    # 1) trouver le groupe ou instance
    entity = sel.find { |e| e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance) }
    unless entity
      UI.messagebox("Sélectionnez un groupe ou un composant.")
      return
    end

    # 2) saisir paramètres
    params = ScaleWithMargins::ScaleDialog.show
    return unless params

    model.start_operation("Scale With Margins", true)
    begin
      # 3) si c'est une instance, la convertir en groupe
      group = if entity.is_a?(Sketchup::ComponentInstance)
        entity.to_group
      else
        entity
      end

      # 4) calcul des bornes et marges
      b  = group.bounds
      x0 = b.min.x + params[:mmin_x]; x1 = b.max.x - params[:mmax_x]
      y0 = b.min.y + params[:mmin_y]; y1 = b.max.y - params[:mmax_y]
      z0 = b.min.z + params[:mmin_z]; z1 = b.max.z - params[:mmax_z]
      fx = (params[:final_x] - (params[:mmin_x] + params[:mmax_x])) / (x1 - x0)
      fy = (params[:final_y] - (params[:mmin_y] + params[:mmax_y])) / (y1 - y0)
      fz = (params[:final_z] - (params[:mmin_z] + params[:mmax_z])) / (z1 - z0)
      if [fx, fy, fz].any? { |f| f <= 0 }
        UI.messagebox("Facteur ≤ 0 – vérifiez vos marges et dimensions.")
        return
      end

      # 5) axe perso (optionnel)
      edge = sel.find { |e| e.is_a?(Sketchup::Edge) }
      axis_tr = if edge
        vx = edge.start.position.vector_to(edge.end.position).normalize
        vz = Geom::Vector3d.new(0,0,1)
        vy = vz * vx
        Geom::Transformation.axes(b.min, vx, vy, vz)
      end

      # 6) exécution
      ScaleWithMargins::ScaleProcessor
        .new(group, params,
             x0, x1, y0, y1, z0, z1,
             fx, fy, fz,
             axis_tr)
        .execute

    rescue => e
      UI.messagebox("Erreur plugin : #{e.message}")
    ensure
      model.commit_operation
    end
  end
end

# Chargement des modules
require File.join(ScaleWithMargins::PLUGIN_ROOT, 'dialog')
require File.join(ScaleWithMargins::PLUGIN_ROOT, 'processor')



