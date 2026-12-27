import BihLaw.Findings.Bih3591

/-!
# BIH-3594 (rejected): health contribution base of a host who lives from letting rooms: 30% of the average gross wage (RS Zakon o doprinosima čl. 11 tač. 3) vs at least 70% (čl. 11 tač. 1)

Decided in MH-2441. Source: `BihLaw/Findings/Bih3591.lean`.

* čl. 11 tač. 1: 'za lica koja obavljaju preduzetničku djelatnost iznosi najmanje 70% prosječne bruto plate …'
* čl. 11 tač. 3: 'za lica koja su obveznici doprinosa iz člana 5. tačka 5) i člana 6. t. 7) i 8) ovog zakona osnovica doprinosa iznosi 30% od prosječne bruto plate …'
* čl. 3 st. 2: 'Licima koja obavljaju preduzetničku djelatnost, u smislu ovog zakona, smatraju se lica koja obavljaju djelatnost iz člana 14. stav 2. Zakona, kojim se uređuje
  oporezivanje dohotka …' (every economic activity of the classification carried on for profit by services on the market, except the liberal professions).
* čl. 5 tač. 5: 'koje samostalno obavlja ugostiteljsku djelatnost pružanjem usluga smještaja, ishrane i pića u apartmanu, kući za odmor i sobi za iznajmljivanje koje je upisano u
  registar …, pod uslovom da nije obveznik doprinosa na osnovu radnog odnosa ili korisnik prava na penziju'.

**Tač. 1 is the general rule and tač. 3 the special one.** Tač. 1 names everybody who carries on an entrepreneurial activity; unlike čl. 3 st. 1 tač. 6 it does not say 'kao osnovno
zanimanje'. Tač. 3 lists three narrower groups: pensioners with income from such an activity (čl. 6 tač. 7), those who have it as a side occupation (tač. 8), and hosts. The first two
are entrepreneurs by their own words, so tač. 3 must be an exception of tač. 1 for them, or it would never apply; the host stands in the same list. Providing accommodation, food
and drink to guests is a service on the market in the sense of čl. 14 st. 2, so every host of čl. 5 tač. 5 is in tač. 1 too. If some host were not an entrepreneur, tač. 1 would not reach
them and nothing would collide. *Lex specialis* gives the host 30%.

Čl. 15 tač. 3 and 10 with čl. 16 st. 2 of the Zakon o obaveznom zdravstvenom osiguranju order the grounds of insurance, not the bases, and čl. 103 st. 1 tač. 1 there leaves the bases to
this law. The reading not taken ties tač. 1 to the persons of čl. 3 st. 1 tač. 6 (main occupation); then the conditions cross: `conflict_if_main_occupation_only`.
-/

namespace BihLaw.Findings.Bih3594

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih3591

/-- The activity carried on. -/
inductive Activity where
  /-- registered letting with accommodation, food and drink (čl. 5 tač. 5) -/
  | hosting
  /-- another entrepreneurial activity of ZPD čl. 14 st. 2 -/
  | otherTrade
  | none
  deriving DecidableEq, Repr

structure Person where
  activity : Activity
  /-- 'kao osnovno zanimanje' -/
  mainOccupation : Bool
  /-- owes contributions from a contract of employment -/
  employed : Bool
  pensioner : Bool
  /-- average gross wage of the previous year, in fening -/
  average : Nat
  deriving Repr

/-- Čl. 11 tač. 1 with čl. 3 st. 2. Conditions: carries on an entrepreneurial activity, hosting included. -/
def item1 : Norm Person Base :=
  { source := zd "čl. 11 tač. 1", scope := fun p => p.activity ≠ .none, deontic := .duty fun p b => 70 * p.average ≤ 100 * b }

/-- Čl. 11 tač. 3 for the person of čl. 5 tač. 5. Conditions: registered host; owes nothing from employment; no pension. -/
def item3 : Norm Person Base :=
  { source := zd "čl. 11 tač. 3", scope := fun p => p.activity = .hosting ∧ p.employed = false ∧ p.pensioner = false
    deontic := .duty fun p b => 100 * b = 30 * p.average }

def host : Person := { activity := .hosting, mainOccupation := true, employed := false, pensioner := false, average := 200000 }

theorem narrower : MoreSpecific item3 item1 :=
  ⟨fun _ h e => Activity.noConfusion (h.1.symm.trans e),
   { host with activity := .otherTrade }, fun e => Activity.noConfusion e, fun h => Activity.noConfusion h.1⟩

/-- The rule for hosts prevails: the finding is rejected. -/
theorem settled : Settled item3 item1 :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem no_conflict : ¬ GenuineConflict item3 item1 :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- Tač. 1 read as if it said 'iz člana 3. stav 1. tačka 6)': main occupation, no pension. -/
def item1Main : Norm Person Base :=
  { item1 with scope := fun p => p.activity ≠ .none ∧ p.mainOccupation = true ∧ p.pensioner = false }

/-- Control, the reading not taken: a host who lives from letting would be under both, and neither rule narrower. -/
theorem conflict_if_main_occupation_only : GenuineConflict item3 item1Main := by
  refine genuine_of_one_act (s := host) (t₁ := { host with mainOccupation := false }) (t₂ := { host with activity := .otherTrade })
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨fun e => Activity.noConfusion e, rfl, rfl⟩, ?_⟩ rfl
    ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1) ⟨fun e => Activity.noConfusion e, rfl, rfl⟩ (fun h => Activity.noConfusion h.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro (b : Nat) ⟨h, h'⟩
  have h1 : 100 * b = 30 * 200000 := h
  have h2 : 70 * 200000 ≤ 100 * b := h'
  omega

end BihLaw.Findings.Bih3594
