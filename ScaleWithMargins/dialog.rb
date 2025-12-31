# dialog.rb
module ScaleWithMargins
  class ScaleDialog
    def self.show
      prompts = [
        "Longueur X finale (mm)", "Profondeur Y finale (mm)", "Hauteur Z finale (mm)",
        "Marge min X (mm)",       "Marge max X (mm)",
        "Marge min Y (mm)",       "Marge max Y (mm)",
        "Marge min Z (mm)",       "Marge max Z (mm)"
      ]
      defaults = [
        600.mm, 400.mm, 600.mm,
        40.mm,  40.mm,
        0.mm,   0.mm,
        40.mm,  40.mm
      ]
      res = UI.inputbox(prompts, defaults, "Scale With Margins")
      return nil unless res
      keys = [:final_x,:final_y,:final_z,
              :mmin_x,:mmax_x,
              :mmin_y,:mmax_y,
              :mmin_z,:mmax_z]
      Hash[keys.zip(res)]
    end
  end
end

