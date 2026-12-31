# Synthesis and STA Scripts

- [synthesis.ys](synthesis.ys): Yosys flow for mapping RTL to SKY130 HD cells using the genuine Liberty timing model.
- [timing.tcl](timing.tcl): OpenSTA driver that reads Liberty, mapped netlist, and SDC, then checks setup and reports paths.
- `sky130_fd_sc_hd__tt_025C_1v80.lib`: SKY130 HD typical-corner timing library used by the recorded runs (about 12.7 MB).

Run from the project root so relative paths resolve. Review [library documentation](../docs/sky130_liberty_installation.md) and [environment notes](../environment_and_tools.md). The library is included for this experiment's reproducibility; check its upstream provenance and licensing before reuse/redistribution in other projects. Scripts and logs are specific to the recorded tool versions and may need adaptation on a newer installation.