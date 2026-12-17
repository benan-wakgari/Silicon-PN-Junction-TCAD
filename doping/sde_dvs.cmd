;TCAD Lab 6: Parameterized PN Junction
;Create the geometry, doping, contacts, and mesh.

;Start with an empty structure.
(sde:clear)
(sdegeo:set-auto-region-naming OFF)

;Device dimensions in micrometers.
;Read Wp and Wn from the Workbench parameter table.
(define L 0.5)
(define Wp @Wp@)
(define Wn @Wn@)

;Doping concentrations in cm^-3.
(define p_doping @p_doping@)
(define n_doping @n_doping@)

;Whole-device mesh limits in micrometers.
(define xmax 0.2)
(define xmin 0.1)
(define ymax 0.2)
(define ymin 0.1)

;Create the p-type silicon region.
(sdegeo:create-rectangle (position 0 0 0) (position L Wp 0) "Silicon" "p_region")

;Create the n-type silicon region.
;The PN junction is located at y = Wp.
(sdegeo:create-rectangle (position 0 Wp 0) (position L (+ Wp Wn) 0) "Silicon" "n_region")

;Create the aluminum contact regions.
(sdegeo:create-rectangle (position 0 -0.1 0) (position L 0 0) "Aluminum" "p_contact")
(sdegeo:create-rectangle (position 0 (+ Wp Wn) 0) (position L (+ Wp Wn 0.1) 0) "Aluminum" "n_contact")

;Define and apply the p-region acceptor doping.
(sdedr:define-constant-profile "p_r_profile" "BoronActiveConcentration" p_doping)
(sdedr:define-constant-profile-region "ConstantProfilePlacement_p" "p_r_profile" "p_region")

;Define and apply the n-region donor doping.
(sdedr:define-constant-profile "n_r_profile" "PhosphorusActiveConcentration" n_doping)
(sdedr:define-constant-profile-region "ConstantProfilePlacement_n" "n_r_profile" "n_region")

;Define the electrical contacts.
;Keep the terminal names used in the original SDevice file.
(sdegeo:define-contact-set "p_reg" 4 (color:rgb 1 0 0) "##")
(sdegeo:define-contact-set "n_reg" 4 (color:rgb 0 1 0) "##")

;Assign the p-side terminal at y = 0.
(sdegeo:set-current-contact-set "p_reg")
(sdegeo:set-contact (list (car (find-edge-id (position (/ L 2) 0 0)))) "p_reg")

;Assign the n-side terminal at y = Wp + Wn.
(sdegeo:set-current-contact-set "n_reg")
(sdegeo:set-contact (list (car (find-edge-id (position (/ L 2) (+ Wp Wn) 0)))) "n_reg")

;Define the whole-device mesh window.
;The coordinates follow the silicon geometry: x = L, y = Wp + Wn.
(sdedr:define-refeval-window "RefEvalWin_sub" "Rectangle" (position 0 0 0) (position L (+ Wp Wn) 0))
(sdedr:define-refinement-size "RefinementDefinition_sub" xmax ymax xmin ymin)
(sdedr:define-refinement-placement "RefinementPlacement_sub" "RefinementDefinition_sub" (list "window" "RefEvalWin_sub"))

;Refine the mesh within 0.05 micrometers of the junction.
(sdedr:define-refeval-window "RefEvalWin_jct" "Rectangle" (position 0 (- Wp 0.050) 0) (position L (+ Wp 0.050) 0))
(sdedr:define-refinement-size "RefinementDefinition_jct" (/ xmax 10) (/ ymax 10) (/ xmin 100) (/ ymin 100))
(sdedr:define-refinement-placement "RefinementPlacement_jct" "RefinementDefinition_jct" (list "window" "RefEvalWin_jct"))

;Use a different output name for each Workbench node.
(sde:set-project-name "n@node@")
(sdesnmesh:iocontrols "outputFile" "n@node@")

;Save the model and generate the mesh.
(sde:save-model "n@node@")
(sde:set-meshing-command "snmesh")
(sde:build-mesh "" "n@node@")
