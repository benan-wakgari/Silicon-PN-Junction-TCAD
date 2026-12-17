#setdep @previous@

* Purpose: Forward/reverse sweeps and high-field outputs for Challenge 1.

File {
  Grid    = "@tdr@"
  Current = "@plot@"
  Plot    = "@tdrdat@"
  Output  = "@log@"
}

Electrode {
  { Name="p_contact" Voltage=0.0 }
  { Name="n_contact" Voltage=0.0 }
}

Physics {
  Temperature = 300
  Fermi

  Mobility(
    DopingDependence
    HighFieldSaturation(GradQuasiFermi)
  )

  Recombination(
    SRH(DopingDependence TempDependence)
    Band2Band
    Avalanche
  )

  EffectiveIntrinsicDensity(
    BandGapNarrowing(oldSlotboom)
  )
}

Plot {
  Doping DonorConcentration AcceptorConcentration
  ElectricField/Vector Potential SpaceCharge
  BandGap BandGapNarrowing
  ConductionBand ValenceBand
  eQuasiFermi hQuasiFermi
  eDensity hDensity
  eMobility hMobility
  eDriftVelocity/Vector hDriftVelocity/Vector
  TotalCurrent/Vector eCurrent/Vector hCurrent/Vector
  SRHRecombination
  Band2BandGeneration eBand2BandGeneration hBand2BandGeneration
  AvalancheGeneration eAvalanche hAvalanche
}

Math {
  eMobilityAveraging = ElementEdge
  hMobilityAveraging = ElementEdge
  ParallelToInterfaceInBoundaryLayer(FullLayer -ExternalBoundary)
  ComputeGradQuasiFermiAtContacts = UseQuasiFermi
  WeightedVoronoiBox

  AutoCNPMinStepFactor = 0
  AutoNPMinStepFactor = 0
  -PlotLoadable
  SimStats
  ExitOnFailure

  Digits = 5
  ErrRef(electron) = 1e8
  ErrRef(hole) = 1e8
  Iterations = 30
  NotDamped = 100
  RHSMin = 1e-8
  EquilibriumSolution(Iterations=100)
  Extrapolate
  AvalDerivatives

  RefDens_eGradQuasiFermi_ElectricField_HFS = 1e8
  RefDens_hGradQuasiFermi_ElectricField_HFS = 1e8
  Method = ParDiSo
  NumberOfThreads = 4
  ParallelLicense(Wait)
  Wallclock
}

Solve {
  Coupled(Iterations=100 LineSearchDamping=1e-4) { Poisson }
  Coupled(Iterations=100) { Poisson Electron Hole }

  * Save the zero-bias state so each branch can start at equilibrium.
  Save(FilePrefix="n@node@_equilibrium")

  * Reverse I-V: zero to VR. Plot states every 0.5 V when VR=-6 V.
  NewCurrentFile="Reverse_"
  Quasistationary(
    InitialStep=1e-3 Increment=1.3 Decrement=2
    MinStep=1e-8 MaxStep=0.01
    Goal { Name="p_contact" Voltage=@VR@ }
  ) {
    Coupled { Poisson Electron Hole }
    Plot(FilePrefix="n@node@_reverse_sweep"
      Time=(Range=(0 1) Intervals=12) NoOverWrite)
  }

  * This named state is written only after the reverse target is reached.
  Plot(FilePrefix="n@node@_reverse_end")

  * Restore equilibrium, then obtain the independent forward branch.
  Load(FilePrefix="n@node@_equilibrium")
  NewCurrentFile="Forward_"
  Quasistationary(
    InitialStep=1e-3 Increment=1.3 Decrement=2
    MinStep=1e-8 MaxStep=0.02
    Goal { Name="p_contact" Voltage=@VD@ }
  ) {
    Coupled { Poisson Electron Hole }
  }
  Plot(FilePrefix="n@node@_forward_end")
}
