; Purpose: Build and mesh the integrated diode for TCAD Challenge 1.
; Coordinates: x is depth; y is horizontal distance; lengths are um.
; Assumptions not explicitly specified in the handout:
;   p-type substrate and 0.10 um lateral n-well margins.
; Piecewise-constant active dopings are used, as in the build strategy.

(sde:clear)
(sdegeo:set-auto-region-naming OFF)
(sdegeo:set-default-boolean "ABA")

; Geometry dimensions from the handout.
(define substrate_length_BW 1.95)
(define substrate_thickness_BW 0.8)
(define p_well_thickness_BW 0.2)
(define n_well_thickness_BW 0.35)
(define p_contact_dx_BW 0.05)
(define p_contact_length_BW 0.15)
(define n_contact_dx_BW 0.05)
(define n_contact_length_BW 0.2)
(define p_well_dx_BW 0.1)
(define oxide_thickness_BW 0.05)
(define oxide_left_BW 0.4)
(define oxide_center_BW 1.0)

; Explicit modeling choices where the handout is incomplete.
(define n_well_margin_BW 0.10)
(define substrate_species_BW "BoronActiveConcentration")

; Workbench supplies only the two well doping concentrations.
(define p_well_doping_BW @pwell_doping_concentration@)
(define n_well_doping_BW @nwell_doping_concentration@)
(define substrate_doping_BW 1e12)
(define terminal_doping_BW 1e20)

; Derived horizontal coordinates.
(define p_left_BW oxide_left_BW)
(define p_right_BW (+ p_left_BW p_contact_length_BW))
(define n_left_BW (+ p_right_BW oxide_center_BW))
(define n_right_BW (+ n_left_BW n_contact_length_BW))
(define p_well_left_BW (- p_left_BW p_well_dx_BW))
(define p_well_right_BW (+ p_right_BW p_well_dx_BW))
(define n_well_right_BW (- substrate_length_BW n_well_margin_BW))

; Build large regions first. ABA lets each new region replace overlap.
(sdegeo:create-rectangle
  (position 0 0 0)
  (position substrate_thickness_BW substrate_length_BW 0)
  "Silicon" "substrate")
(sdegeo:create-rectangle
  (position 0 n_well_margin_BW 0)
  (position n_well_thickness_BW n_well_right_BW 0)
  "Silicon" "n_well")
(sdegeo:create-rectangle
  (position 0 p_well_left_BW 0)
  (position p_well_thickness_BW p_well_right_BW 0)
  "Silicon" "p_well")

; Highly doped silicon terminal regions, not aluminum rectangles.
(sdegeo:create-rectangle
  (position 0 p_left_BW 0)
  (position p_contact_dx_BW p_right_BW 0)
  "Silicon" "p_plus")
(sdegeo:create-rectangle
  (position 0 n_left_BW 0)
  (position n_contact_dx_BW n_right_BW 0)
  "Silicon" "n_plus")

; Oxide leaves an opening above each terminal region.
(sdegeo:create-rectangle
  (position (- oxide_thickness_BW) 0 0)
  (position 0 p_left_BW 0) "Oxide" "oxide_left")
(sdegeo:create-rectangle
  (position (- oxide_thickness_BW) p_right_BW 0)
  (position 0 n_left_BW 0) "Oxide" "oxide_center")
(sdegeo:create-rectangle
  (position (- oxide_thickness_BW) n_right_BW 0)
  (position 0 substrate_length_BW 0) "Oxide" "oxide_right")

; Apply doping by region after completing all Boolean operations.
(sdedr:define-constant-profile "Dop_sub" substrate_species_BW substrate_doping_BW)
(sdedr:define-constant-profile-region "Place_sub" "Dop_sub" "substrate")
(sdedr:define-constant-profile "Dop_nwell" "PhosphorusActiveConcentration" n_well_doping_BW)
(sdedr:define-constant-profile-region "Place_nwell" "Dop_nwell" "n_well")
(sdedr:define-constant-profile "Dop_pwell" "BoronActiveConcentration" p_well_doping_BW)
(sdedr:define-constant-profile-region "Place_pwell" "Dop_pwell" "p_well")
(sdedr:define-constant-profile "Dop_pplus" "BoronActiveConcentration" terminal_doping_BW)
(sdedr:define-constant-profile-region "Place_pplus" "Dop_pplus" "p_plus")
(sdedr:define-constant-profile "Dop_nplus" "PhosphorusActiveConcentration" terminal_doping_BW)
(sdedr:define-constant-profile-region "Place_nplus" "Dop_nplus" "n_plus")

; Assign electrical contacts to the exposed top silicon edges.
(sdegeo:define-contact-set "p_contact" 4 (color:rgb 1 0 0) "##")
(sdegeo:define-contact-set "n_contact" 4 (color:rgb 0 0 1) "##")
(sdegeo:set-contact
  (list (car (find-edge-id (position 0 (/ (+ p_left_BW p_right_BW) 2) 0))))
  "p_contact")
(sdegeo:set-contact
  (list (car (find-edge-id (position 0 (/ (+ n_left_BW n_right_BW) 2) 0))))
  "n_contact")

; Whole-device mesh: xmax, ymax, xmin, ymin, in um.
(sdedr:define-refeval-window "Win_all" "Rectangle"
  (position (- oxide_thickness_BW) 0 0)
  (position substrate_thickness_BW substrate_length_BW 0))
(sdedr:define-refinement-size "Mesh_sub" 0.056 0.056 0.028 0.028)
(sdedr:define-refinement-placement "Place_mesh_sub" "Mesh_sub" (list "window" "Win_all"))

; Finer mesh throughout the well zone; refine at doping transitions.
(sdedr:define-refeval-window "Win_wells" "Rectangle"
  (position 0 n_well_margin_BW 0)
  (position n_well_thickness_BW n_well_right_BW 0))
(sdedr:define-refinement-size "Mesh_wells" 0.021 0.021 0.0056 0.0056)
(sdedr:define-refinement-function "Mesh_wells" "DopingConcentration" "MaxTransDiff" 1.0)
(sdedr:define-refinement-placement "Place_mesh_wells" "Mesh_wells" (list "window" "Win_wells"))

; Keep the node-specific output convention from the working ZIP.
(sde:set-project-name "n@node@")
(sdesnmesh:iocontrols "outputFile" "n@node@")
(sde:save-model "n@node@")
(sde:set-meshing-command "snmesh")
(sde:build-mesh "" "n@node@")
