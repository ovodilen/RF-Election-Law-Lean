import Lake
open Lake DSL

package «rf-election-law-lean» where
  -- Keep the first iteration dependency-free.

lean_lib RFElectionLaw where
  roots := #[`RFElectionLaw]
