import BihLaw.Patterns.Numeric

/-!
# BIH-4069: weapons seized from a legal person: the Republic's after six months from the temporary seizure (RS Zakon o oružju i municiji čl. 55 st. 4) vs to be sold within six months from the final decision (čl. 56 st. 1, 3)

Formalized in MH-3549. Zakon o oružju i municiji, Službeni glasnik Republike Srpske 26/16, 18/17, 31/18, 58/19, 86/24, 62/25, 67/26; the two rules stand since 26/16. Transliterated:
* čl. 55 st. 1: the police seize weapons from a legal person or entrepreneur where the reasons for holding them have ended, or čl. 31 st. 2 was not kept. St. 2, 3: appeal within 15 days, then an administrative dispute.
* čl. 55 st. 4: 'Ukoliko pravno lice ili preduzetnik u roku od šest mjeseci privremenog oduzimanja ne nađe kupca, oružje postaje vlasništvo Republike Srpske.'
* čl. 56 st. 1: 'Rješenje iz člana 54. st. 5. i 6. i člana 55. stav 1. ovog zakona sadrži i pouku vlasniku da u roku od šest mjeseci po pravosnažnosti rješenja sam nađe kupca ili ga proda posredstvom ovlašćenog prodavca.'
  St. 2: no such advice where the seizure rests on čl. 54 st. 1 tač. 1. St. 3: 'Ako vlasnik … ne postupi u skladu sa stavom 1. ovog člana, oružje i municija postaju vlasništvo Republike Srpske.'
* čl. 57 st. 1: temporary seizure 'odmah i prije pokretanja upravnog, prekršajnog i krivičnog postupka', where circumstances show that the weapon could be misused.

**How the words are read.**
* 'Privremeno oduzimanje' in čl. 55 st. 4 is the seizure of čl. 57, the only one the act calls so; it can come before the decision of čl. 55 st. 1.
* Conduct: the month in which the owner sells to a buyer found then. Once the weapon is the Republic's, the former owner can no longer sell it: čl. 55 st. 4 is a bar on a later sale. Čl. 56 lets the owner sell for six months from
  finality; st. 3 passes the weapon to the Republic only after that, so st. 1 is more than advice.
* Periods are counted in months from one starting point; the witness needs no finer count.
* The conditions cross: čl. 55 st. 4 also covers a temporary seizure that no final decision has followed, čl. 56 also natural persons. The stale 'st. 5. i 6.' in čl. 56 st. 1 means the decisions under čl. 54; it does not touch the witness.

**The open doubt: how the two articles divide the field.** No words decide.
* Čl. 55 st. 4 may speak only for the time until a decision is final; then čl. 56 takes over and nothing collides (`no_conflict_if_until_decision`).
* 'Privremeno oduzimanje' may be a loose name for the seizure of st. 1 itself. Then čl. 55 st. 4 is the special rule for legal persons and prevails, if čl. 56 is compared whole (`settled_if_seizure_itself`). Compared for the decision of
  čl. 55 st. 1 alone, which čl. 56 names, the conditions are equal and the conflict stays (`conflict_if_art55_decision_alone`).
-/

namespace BihLaw.Findings.Bih4069

open BihLaw BihLaw.Patterns

inductive Ground where
  /-- čl. 54 st. 1 tač. 1, a weapon acquired without approval: no advice, no sale (čl. 56 st. 2) -/
  | acquiredWithoutApproval
  /-- another ground of čl. 54 -/
  | otherArt54
  /-- čl. 55 st. 1 -/
  | art55
  deriving DecidableEq, Repr

/-- A weapon taken from its owner. -/
structure Seizure where
  /-- The owner is a legal person or an entrepreneur (otherwise a natural person). -/
  business : Bool
  /-- The weapon was seized temporarily (čl. 57). -/
  temporary : Bool
  /-- The month in which it was taken. -/
  taken : Nat
  ground : Ground
  /-- A decision on the seizure is final. -/
  decisionFinal : Bool
  /-- The month in which it became final. -/
  finalMonth : Nat
  deriving DecidableEq, Repr

/-- The month in which the owner sells the weapon. -/
abbrev SaleMonth := Nat

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о оружју и муницији",
    gazette := "Službeni glasnik Republike Srpske 26/16, 18/17, 31/18, 58/19, 86/24 (odluka Ustavnog suda), 62/25, 67/26", article }

/-- čl. 55 st. 4 (quoted above). Conditions: a legal person or entrepreneur; a temporary seizure. Compliant: no sale by the owner later than six months after it. -/
def fromSeizure : Norm Seizure SaleMonth :=
  { source := law "čl. 55 st. 4"
    enacted := 20160412
    scope := fun s => s.business = true ∧ s.temporary = true
    deontic := .duty fun s c => c ≤ s.taken + 6 }

/-- čl. 56 st. 1 and 3 (quoted above). Conditions: a final decision under čl. 54, but not st. 1 tač. 1, or under čl. 55 st. 1. Allowed: a sale within six months from finality. -/
def fromFinality : Norm Seizure SaleMonth :=
  { source := law "čl. 56 st. 1 i 3"
    enacted := 20160412
    scope := fun s => s.decisionFinal = true ∧ ((s.business = false ∧ s.ground = .otherArt54) ∨ (s.business = true ∧ s.ground = .art55))
    deontic := .permission fun s c => s.finalMonth ≤ c ∧ c ≤ s.finalMonth + 6 }

/-- A security company's weapons, seized temporarily in month 0; the decision of čl. 55 st. 1 is final, after an appeal, in month 5. -/
def company : Seizure := { business := true, temporary := true, taken := 0, ground := .art55, decisionFinal := true, finalMonth := 5 }

/-- The same with no final decision yet. -/
def undecided : Seizure := { company with decisionFinal := false }

/-- A natural person's weapon under a final decision. -/
def naturalPerson : Seizure := { company with business := false, ground := .otherArt54 }

theorem company_final : fromFinality.scope company := ⟨rfl, Or.inr ⟨rfl, rfl⟩⟩

theorem collide : Collide fromFinality fromSeizure company :=
  ⟨Norm.applies_of_no_exceptions rfl company_final, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, 8, ⟨by decide, by decide⟩, fun h => absurd h (by decide)⟩

/-- The witness in words: the company above finds a buyer in month 8. The decision against it is one of čl. 55 st. 1, final in month 5, so čl. 56 lets it sell until month 11. Its weapons were seized temporarily in month 0, so by
čl. 55 st. 4 they have been the Republic's since the end of month 6. Each rule has cases the other lacks, in one act, without a clause between them. -/
theorem conflict : GenuineConflict fromFinality fromSeizure :=
  genuine_of_one_act (s := company) collide rfl (t₁ := naturalPerson) (t₂ := undecided)
    ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩ (fun h => Bool.noConfusion h.1) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls -/

/-- čl. 55 st. 4 giving way once a decision that čl. 56 covers is final. -/
def untilDecision : Norm Seizure SaleMonth :=
  { fromSeizure with exceptions := [{ source := law "čl. 56 st. 1", holds := fromFinality.scope }] }

theorem no_conflict_if_until_decision : ¬ GenuineConflict fromFinality untilDecision :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.2 _ (List.mem_singleton.2 rfl) ha.1

/-- čl. 55 st. 4 if its 'privremeno oduzimanje' is the seizure of st. 1 itself. -/
def seizureItself : Norm Seizure SaleMonth :=
  { fromSeizure with scope := fun s => s.decisionFinal = true ∧ s.business = true ∧ s.ground = .art55 }

theorem settled_if_seizure_itself : Settled seizureItself fromFinality :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inr h.2⟩, naturalPerson, ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 56 for the decision of čl. 55 st. 1 alone. -/
def fromFinalityArt55 : Norm Seizure SaleMonth := { fromFinality with scope := seizureItself.scope }

theorem conflict_if_art55_decision_alone : GenuineConflict fromFinalityArt55 seizureItself :=
  ⟨company, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, collide.2.2⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih4069
