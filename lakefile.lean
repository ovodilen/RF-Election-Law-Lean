import Lake
open Lake DSL

package «rf-election-law-lean» where
  -- Keep the first iteration dependency-free.

@[default_target]
lean_lib RFElectionLaw where
  roots := #[`RFElectionLaw]
  moreLeanArgs := #["-DmaxRecDepth=100000", "-DmaxHeartbeats=1000000", "-s", "32768"]
