#setdep @previous@

File {
  Grid    = "@tdr@"
  Current = "@plot@"
  Plot    = "@tdrdat@"
  Output  = "@log@"
}

Electrode {
  { Name="p_reg" Voltage=0.0 }
  { Name="n_reg" Voltage=0.0 }
}

Physics {
  Temperature = 300

  Mobility(
    PhuMob
    HighFieldSaturation(GradQuasiFermi)
  )

  Recombination(SRH)

  EffectiveIntrinsicDensity(
    BandGapNarrowing(oldSlotboom)
  )

  Fermi
}

Plot {
  Doping
  DonorConcentration
  AcceptorConcentration

  ElectricField/Vector
  Potential
  SpaceCharge

  eDensity
  hDensity

  eDriftVelocity/Vector
  hDriftVelocity/Vector

  TotalCurrent/Vector
  eCurrent/Vector
  hCurrent/Vector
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

  Iterations = 10
  NotDamped = 100
  RHSMin = 1e-8

  EquilibriumSolution(Iterations=100)
  Extrapolate

  RefDens_eGradQuasiFermi_ElectricField_HFS = 1e8
  RefDens_hGradQuasiFermi_ElectricField_HFS = 1e8

  Method = ParDiSo
  NumberOfThreads = 4
  ParallelLicense(Wait)
  Wallclock
}

Solve {
  Coupled(Iterations=100 LineSearchDamping=1e-4) {
    Poisson
  }

  Coupled(Iterations=100) {
    Poisson Electron Hole
  }

  NewCurrentFile="IV_"

  Quasistationary(
    InitialStep=1e-3
    Increment=1.4
    MinStep=1e-7
    MaxStep=0.02

    Goal {
      Name="p_reg"
      Voltage=1.0
    }
  ) {
    Coupled {
      Poisson Electron Hole
    }
  }
}
