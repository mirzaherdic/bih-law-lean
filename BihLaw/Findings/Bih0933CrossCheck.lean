import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0933, cross-check (MH-1191)

Second formalization, written without reading `BihLaw.Findings.Bih0933` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-sarajevo/zakon-o-drzavnoj-sluzbi-u-kantonu-sarajevo/` (čl. 1–4, 9, 28, 32–39, 43, 67–71, 75, 78),
`corpus/fbih/zakon-o-upravnom-postupku/` (čl. 1–4, 11, 98, 200, 208, 217–228) and
`corpus/fbih/zakon-o-drzavnoj-sluzbi-u-federaciji-bosne-i-hercegovine/` (čl. 1, 30, 74a).

**The law.**

* Zakon o državnoj službi u Kantonu Sarajevo čl. 38 st. 4: "Agencija objavljuje rezultate javnog konkursa na oglasnoj
  ploči i pisano obavještava sve kandidate o rezultatima koje su postigli."; st. 5: "Obavještenje Agencije iz stava (4)
  ovog člana ima karakter zaključka u upravnom postupku na koji kandidati imaju pravo žalbe Odboru za žalbe u roku od
  osam dana od dana njegovog prijema."
* Zakon o upravnom postupku (FBiH) čl. 220 st. 1: "Protiv zaključka može se izjaviti posebna žalba samo kad je to ovim
  ili drugim zakonom izričito predviđeno."; st. 2: "Žalba se izjavljuje u istom roku, na isti način i istom organu kao i
  žalba protiv rješenja."; čl. 227 st. 1: "Žalba protiv rješenja se podnosi u roku od 15 dana, ako zakonom nije drugačije
  određeno."

**Why both bind.** The Agency is an administrative body of the Federation, to which the cantonal law entrusts the
recruitment procedure (čl. 67 st. 1); ZUP čl. 1 st. 1 binds 'organi uprave Federacije' and those of the canton alike. The
cantonal law itself calls the notice a conclusion in administrative procedure and gives the appeal, which is what čl. 220
st. 1 asks for before st. 2 applies. Only a 'poseban federalni zakon' may depart from the ZUP (čl. 2); cantonal rules must
be 'sukladna ovom zakonu' (čl. 1 st. 2).

**Readings.**

* Čl. 220 st. 2 has no clause giving way to another law. The clause 'ako zakonom nije drugačije određeno' is in čl. 227
  st. 1 and is about the appeal against a *rješenje*. Čl. 220 st. 2 takes over the result, whatever it is: the period for a
  zaključak is the period for a rješenje. So the collision does not need an answer to the question whether 'zakonom'
  in čl. 227 st. 1 includes a cantonal law. If it does not, the period is 15 days. If it does, the cantonal law sets the
  period for its decisions at 15 days too (čl. 28 st. 4), and for the decision on appointment, which ends the
  competition, it sets none (čl. 39 st. 11), so again 15.
* The other reading is that the clause of čl. 227 st. 1 is carried over with the period, for a cantonal law as well, so
  that a law may set a period for the zaključak apart from the rješenje. The cantonal rule would then prevail
  (`settled_if_clause_carried_over`). It is not taken: it empties 'u istom roku', and čl. 2 names a federal law only.
* ZUP čl. 222 st. 2 leaves 'pravo žalbe' against first-instance *rješenja* of *cantonal* bodies to the cantonal law. The
  notice is a zaključak of a federal body. St. 3 and 4 show the subject: whether an appeal lies, and to which body.
* The FBiH civil service law is no such special federal law: its čl. 30 st. 3 has the notice but no period of appeal, and
  it applies in the cantons only 'u skladu sa zakonima kantona' (čl. 74a).
* Both periods run from receipt (čl. 38 st. 5; ZUP čl. 227 st. 2) and are counted alike (ZUP čl. 98), so only the length
  differs. A wrong instruction on the remedy (ZUP čl. 208 st. 4) protects the party who follows it and changes neither
  period.
-/

namespace BihLaw.Findings.Bih0933CrossCheck

open BihLaw

/-- An appeal against a written act of a body bound by the ZUP, and the state of the law on the appeal's period. -/
structure Situation where
  /-- the act is the Agency's written notice to a candidate of the results of a public competition for a civil service
  post in Kanton Sarajevo (čl. 38 st. 4) -/
  obavjestenjeORezultatima : Bool
  /-- the appellant is a candidate in the competition (čl. 38 st. 5) -/
  kandidat : Bool
  /-- the competition began before the cantonal law entered into force (čl. 78) -/
  zapocetoRanije : Bool
  /-- the body that issued the act is bound by the ZUP (čl. 1 st. 1, 3) -/
  organPoZup : Bool
  /-- the act is a conclusion in administrative procedure (ZUP čl. 218; for the notice: čl. 38 st. 5) -/
  zakljucak : Bool
  /-- a law expressly gives a separate appeal against it (ZUP čl. 220 st. 1; for the notice: čl. 38 st. 5) -/
  posebnaZalbaPredvidjena : Bool
  /-- a period another law validly sets for the appeal against a *rješenje* in the matter, in days (ZUP čl. 227 st. 1) -/
  drugiRokZaRjesenje : Option Nat
  /-- a special federal law regulates the question otherwise (ZUP čl. 2) -/
  posebanFederalniZakon : Bool
  deriving Repr, DecidableEq

/-- ZUP čl. 227 st. 1: the period of the appeal against a rješenje: 15 days, 'ako zakonom nije drugačije određeno'. -/
def rokZaRjesenje (s : Situation) : Nat := s.drugiRokZaRjesenje.getD 15

def srcZds (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o državnoj službi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 31/16, 45/19, 6/25", article }

def srcZup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Čl. 38 st. 5 with st. 4: a candidate appeals against the Agency's notice of the results 'u roku od osam dana od dana
njegovog prijema'. The conduct is the period, in days from receipt, that the Appeals Board applies to the appeal.
Exception: procedures begun before the law end under the earlier one (čl. 78). -/
def zds38 : Norm Situation Nat :=
  { source := srcZds "čl. 38 st. 5",
    scope := fun s => s.obavjestenjeORezultatima = true ∧ s.kandidat = true,
    exceptions := [{ source := srcZds "čl. 78", holds := fun s => s.zapocetoRanije = true }],
    deontic := .duty fun _ c => c = 8 }

/-- ZUP čl. 220 st. 2 with st. 1 and čl. 227 st. 1: a conclusion of a body bound by the ZUP against which a law expressly
gives a separate appeal: the appeal is lodged 'u istom roku … kao i žalba protiv rješenja'. Exception: a special federal
law (čl. 2). -/
def zup220 : Norm Situation Nat :=
  { source := srcZup "čl. 220 st. 2",
    scope := fun s => s.organPoZup = true ∧ s.zakljucak = true ∧ s.posebnaZalbaPredvidjena = true,
    exceptions := [{ source := srcZup "čl. 2", holds := fun s => s.posebanFederalniZakon = true }],
    deontic := .duty fun s c => c = rokZaRjesenje s }

/-- Wherever both govern and the period for a rješenje is not itself eight days, no period honours both. -/
theorem collide_unless_eight {s : Situation} (h₁ : zds38.applies s) (h₂ : zup220.applies s)
    (h : rokZaRjesenje s ≠ 8) : Collide zds38 zup220 s := by
  refine ⟨h₁, h₂, ?_⟩
  intro c hc
  have e₁ : c = 8 := hc.1
  have e₂ : c = rokZaRjesenje s := hc.2
  exact h (e₂.symm.trans e₁)

/-- A candidate who has received the Agency's notice of the results appeals; the period for a rješenje is as given. -/
def slucaj (rok : Option Nat) : Situation := ⟨true, true, false, true, true, true, rok, false⟩

theorem zds38_slucaj (rok : Option Nat) : zds38.applies (slucaj rok) := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  rw [List.mem_singleton.mp he]
  exact Bool.false_ne_true

theorem zup220_slucaj (rok : Option Nat) : zup220.applies (slucaj rok) := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  rw [List.mem_singleton.mp he]
  exact Bool.false_ne_true

/-- The Agency notifies a candidate in writing of the results of a public competition for a post in a cantonal body; no
other law sets a period for appeals against a rješenje. The candidate appeals on the tenth day after receipt. Under
čl. 38 st. 5 the period is eight days and the appeal is late; under the ZUP the notice, a conclusion, is appealed in the
same period as a rješenje, 15 days, and the appeal is in time. The laws belong to different legal orders and neither
yields to the other. -/
theorem conflict : GenuineConflict zds38 zup220 :=
  ⟨slucaj none, collide_unless_eight (zds38_slucaj none) (zup220_slucaj none) (by decide),
    unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-! ## Consequences and controls -/

/-- The same if a cantonal law may set the period for a rješenje: čl. 28 st. 4 sets 15 days. -/
theorem collide_if_canton_sets_period : Collide zds38 zup220 (slucaj (some 15)) :=
  collide_unless_eight (zds38_slucaj _) (zup220_slucaj _) (by decide)

/-- On the tenth day after receipt the appeal is late under one period and in time under the other. -/
theorem deseti_dan : ¬ 10 ≤ 8 ∧ 10 ≤ rokZaRjesenje (slucaj none) := by decide

/-- Did a law validly set eight days for the rješenje too, there would be no collision. -/
theorem no_collision_eight {s : Situation} (h : rokZaRjesenje s = 8) : ¬ Collide zds38 zup220 s :=
  fun hc => hc.2.2 8 ⟨rfl, h.symm⟩

/-- Were there a special federal law on the question, the ZUP would give way (čl. 2). -/
theorem no_collision_posebni_federalni {s : Situation} (h : s.posebanFederalniZakon = true) :
    ¬ Collide zds38 zup220 s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

/-- The reading not taken: čl. 220 st. 2 carries over the clause of čl. 227 st. 1 for the conclusion itself, and 'zakon'
includes a law of a canton. -/
def zup220CarriedOver : Norm Situation Nat :=
  { zup220 with yields := fun src => src.rank = .law ∧ src.jurisdiction = .canton "Sarajevo" }

/-- On that reading the cantonal eight days would prevail, and the collision would be no defect. -/
theorem settled_if_clause_carried_over : Settled zds38 zup220CarriedOver := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (fun h => by cases h)
  | posterior => exact absurd hp.1 (fun h => by cases h)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · cases h
    · cases h
    · exact h

end BihLaw.Findings.Bih0933CrossCheck
