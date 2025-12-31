# processor.rb
module ScaleWithMargins
  class ScaleProcessor
    TOL = 1e-6
    def initialize(grp, params, x0,x1,y0,y1,z0,z1,fx,fy,fz,axis_tr)
      @grp, @pr = grp, params
      @x0,@x1,@y0,@y1,@z0,@z1 = x0,x1,y0,y1,z0,z1
      @fx,@fy,@fz = fx,fy,fz
      @axis_tr    = axis_tr
    end

    def execute
      ents = @grp.parent.entities
      apply_axis_tr
      # 1) créer sous-groupes
      @g_margin = ents.add_group
      @g_center = ents.add_group
      tf = @grp.transformation
      # 2) copier entités
      @grp.entities.each { |e| copy_one(e, tf) }
      # 3) ôter original
      ents.erase_entities(@grp)
      # 4) scale centre
      origin = Geom::Point3d.new(@x0,@y0,@z0)
      s = Geom::Transformation.scaling(origin, @fx, @fy, @fz)
      @g_center.transform!(s)
      reset_axis_tr(ents)
    end

    private

    def apply_axis_tr
      return unless @axis_tr
      @grp.transform!(@axis_tr)
      @inv = @axis_tr.inverse
    end

    def reset_axis_tr(ents)
      return unless @inv
      @g_margin.transform!(@inv)
      @g_center.transform!(@inv)
    end

    def copy_one(ent, tf)
      case ent
      when Sketchup::Face
        pts = ent.vertices.map{|v| v.position.transform(tf)}
        tgt = inside?(pts) ? @g_center : @g_margin
        f = tgt.entities.add_face(pts)
        f.reverse! if ent.normal.transform(tf).dot(f.normal) < 0

      when Sketchup::Edge
        pts = [ent.start.position, ent.end.position].map{|p| p.transform(tf)}
        tgt = inside?(pts) ? @g_center : @g_margin
        tgt.entities.add_edges(pts)

      when Sketchup::ComponentInstance
        c = ent.bounds.center.transform(tf)
        tgt = inside_point?(c) ? @g_center : @g_margin
        new_tr = tf * ent.transformation
        tgt.entities.add_instance(ent.definition, new_tr)
      end
    end

    def inside?(pts)
      pts.all?{|p|
        p.x.between?(@x0-TOL,@x1+TOL) &&
        p.y.between?(@y0-TOL,@y1+TOL) &&
        p.z.between?(@z0-TOL,@z1+TOL)
      }
    end
    def inside_point?(p)
      p.x.between?(@x0-TOL,@x1+TOL) &&
      p.y.between?(@y0-TOL,@y1+TOL) &&
      p.z.between?(@z0-TOL,@z1+TOL)
    end
  end
end

