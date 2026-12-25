import BihLaw.Defects

/-!
# BIH-1951: the cantonal ministry decides for persons of čl. 47 st. 1 resident in the Federation when applying (FBiH Zakon o državljanstvu čl. 32 st. 1 tač. b), while čl. 47 st. 1 excepts whoever does 'not' have residence in Republika Srpska

Rejected candidate, proved here (MH-1406). Zakon o državljanstvu Federacije Bosne i Hercegovine (Službene novine Federacije BiH 34/16).

* Čl. 32 st. 1 tač. b: 'za lica iz člana 47. stav (1) ovog zakona, što se odnosi na lica rođena i upisana u matičnu knjigu rođenih na
  teritoriji Republike Srpske koja su na dan 6.4.1992. godine i u momentu podnošenja zahtjeva za sticanje državljanstva Federacije imala
  prebivalište na teritoriji Federacije.'
* Čl. 47 st. 1: 'Sva lica koja su državljani Bosne i Hercegovine … i koja su na dan 6.4.1992. godine imala prebivalište na teritoriji koja sada
  pripada Federaciji smatraju se državljanima Federacije, osim ako nemaju prebivalište u Republici Srpskoj, što je u skladu sa članom 38. stav
  1. Zakona o državljanstvu Bosne i Hercegovine.'
* State Zakon o prebivalištu i boravištu državljana BiH čl. 4 st. 4: 'Državljani mogu prijaviti samo jedno prebivalište na teritoriji Bosne i Hercegovine.'

**Why the rule is not dead, even as printed.** Tač. b names its day, the filing. Čl. 47 st. 1 names none for the residence in Republika
Srpska ('nemaju'). The two exclude each other only if that day is also the day of filing (`dead_if_filing`). If it is the day of the
decision, someone who files in Zenica and moves to Banja Luka before the decision meets both (`not_dead`); if it is 1 January 1998, the day
the state law entered into force and the one čl. 47 st. 2 uses, so does someone who lived in Banja Luka then and in Zenica since
(`not_dead_1998`). A rule with rare cases is not a dead rule.

**What was meant.** 'Osim ako imaju'. The state law, which čl. 47 st. 1 says it follows (čl. 38 st. 1, now čl. 42 st. 1 of 22/16), has the same slip but goes on
'u kojem slučaju se smatraju državljanima toga entiteta': the case it excepts is residence in the other entity. So read the rule has its
ordinary cases on every day (`not_dead_as_meant`). The slip stays, as a fault of wording in čl. 47 st. 1.
-/

namespace BihLaw.Findings.Bih1951

open BihLaw

/-- Where a citizen has residence. One value at a time: only one residence can be registered. -/
inductive Place where
  | federation
  | republikaSrpska
  | brcko
  | none
  deriving DecidableEq, Repr

/-- The days on which čl. 47 st. 1 could look at residence in Republika Srpska. -/
inductive Day where
  /-- 1 January 1998, entry into force of the state law -/
  | stateLaw
  /-- the application is filed -/
  | filing
  /-- the application is decided -/
  | decision
  deriving DecidableEq, Repr

structure Applicant where
  /-- 'državljani Bosne i Hercegovine u skladu sa članom 37.' of the state law -/
  citizenOfBiH : Bool
  /-- 'rođena i upisana u matičnu knjigu rođenih na teritoriji Republike Srpske' -/
  bornAndEnteredInRS : Bool
  /-- residence on 6 April 1992 -/
  in1992 : Place
  /-- residence on each later day -/
  on : Day → Place

/-- Čl. 32 st. 1 tač. b with čl. 47 st. 1, `kept p` saying that residence `p` leaves the person outside the exception, looked at on `d`.
Conduct: whether the cantonal ministry decides. -/
def ruleWith (kept : Place → Prop) (d : Day) : Norm Applicant Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 34/16", article := "čl. 32 st. 1 tač. b" }
    scope := fun s => s.citizenOfBiH = true ∧ s.bornAndEnteredInRS = true ∧ s.in1992 = .federation ∧ kept (s.on d) ∧
      s.on .filing = .federation
    deontic := .duty fun _ ministryDecides => ministryDecides = true }

/-- As printed: 'osim ako nemaju prebivalište u Republici Srpskoj' keeps only those who have it. -/
def rule : Day → Norm Applicant Bool := ruleWith fun p => p = .republikaSrpska

/-- The rejection of BIH-1951: with the residence taken on the day of the decision, one who moved to Republika Srpska after filing meets
every condition as printed. -/
theorem not_dead : ¬ DeadRule (rule .decision) :=
  not_deadRule_of_scope (s := ⟨true, true, .federation, fun
    | .decision => .republikaSrpska
    | _ => .federation⟩) ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- The same with the day the state law entered into force. -/
theorem not_dead_1998 : ¬ DeadRule (rule .stateLaw) :=
  not_deadRule_of_scope (s := ⟨true, true, .federation, fun
    | .stateLaw => .republikaSrpska
    | _ => .federation⟩) ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- The candidate's reading: only if both articles look at the day of filing is the rule dead. -/
theorem dead_if_filing : DeadRule (rule .filing) :=
  fun _ ⟨_, _, _, hrs, hfed⟩ => Place.noConfusion (hrs.symm.trans hfed)

/-- With 'osim ako imaju', a person who never left the Federation is covered whatever the day. -/
theorem not_dead_as_meant (d : Day) : ¬ DeadRule (ruleWith (fun p => p ≠ .republikaSrpska) d) :=
  not_deadRule_of_scope (s := ⟨true, true, .federation, fun _ => .federation⟩) ⟨rfl, rfl, rfl, fun h => Place.noConfusion h, rfl⟩

end BihLaw.Findings.Bih1951
