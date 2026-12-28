import BihLaw.Defeasible

/-!
# BIH-2989, blind cross-check (MH-2741)

Written from the claim and the corpus text, before the first formalization was opened.

* Kanton 10 Zakon o javnom redu i miru (6/23, 7/23) čl. 47: 'Na prekršaje počinjene prije stupanja na snagu ovog Zakona primijenit će se odredbe Zakona o javnom redu i miru
  (…, broj 4/07).' No exception for a milder new law. Čl. 48 ends the law of 2007 otherwise; čl. 49: in force on the eighth day after publication (25 July 2023), 2 August 2023.
* Old fines (4/07). Čl. 9 st. 2: 'Pravna ili fizička osoba koja iznajmi, odnosno ustupi na korištenje prostorije za vršenje prostitucije', 1.000 to 2.000 KM; st. 3, the responsible
  person, 600 to 1.000 KM. Čl. 26: 'Pravna ili fizička osoba koja priredi bakljadu, vatromet ili sličnu priredbu bez propisane najave ili odobrenja, …', 500 to 700 KM.
* New fines (6/23). Čl. 32 st. 2: 'Tko iznajmi, odnosno ustupi …', 200 to 800 KM; st. 3, a legal person or a craftsman, 2.000 to 5.000 KM; st. 4, the responsible person, 500 to 1.000 KM.
  Čl. 25 st. 1: the display without notice, 'te time izazove uznemirenost i dovede u pitanje sigurnost građana', 200 to 400 KM; st. 2, a legal person or a craftsman, 500 to 800 KM;
  st. 3, the responsible person, 300 to 600 KM. So the ranges are apart only for a natural person who is no craftsman. For a legal person the new fine for rooms is heavier.
* Covenant čl. 15 st. 1, third sentence: 'Ako poslije izvršenja ovog krivičnog djela zakon predviđa lakšu kaznu, krivac treba da se koristi time.' Čl. 4 st. 2: no derogation.
* Convention čl. 7 st. 1, second sentence, forbids a heavier penalty than 'one koja se primjenjivala u vrijeme izvršenja'. The milder later law is not printed there; the European Court reads it
  into the article (Scoppola v. Italy (No. 2), §§ 103-109, as cited in the method). `no_collision_on_printed_convention` is the reading on the words alone. Čl. 15 st. 2: no derogation.
* 'Krivično djelo' covers a misdemeanour by its nature, not its name: an inference for the Covenant, the Court's case law for the Convention. It is a condition (`criminalByNature`).
* FBiH Zakon o prekršajima (63/14, 19/25), which governs the proceedings: čl. 19 (mitigation, down to 30 KM for a natural person, čl. 22 st. 4), čl. 27 (a reprimand), čl. 25 (a
  conditional sentence, not executed; old law čl. 33 allows it for čl. 9, not čl. 26), čl. 20 (discontinuance where the fine is at most 1.000 KM), čl. 50 and 52 (limitation).
  Each is a way to stay below the old minimum, and each has grounds; the witness has none. Čl. 23 st. 2 halves what is paid in time, under both laws alike, not the fine imposed.
-/

namespace BihLaw.Findings.Bih2989CrossCheck

open BihLaw

/-- Who is punished. The new law separates a craftsman ('osoba koja obavlja samostalnu poslovnu djelatnost-obrt') from other natural persons; the old one does not. -/
inductive Offender where
  | naturalPerson
  | craftsman
  | legalPerson
  | responsiblePerson
  deriving DecidableEq

inductive Offence where
  /-- lets or gives rooms 'za vršenje prostitucije' -/
  | rooms
  /-- 'priredi bakljadu, vatromet ili sličnu priredbu bez propisane najave ili odobrenja' -/
  | fireworks
  deriving DecidableEq

/-- A court or the police decide on one misdemeanour against public order in Kanton 10. -/
structure Case where
  offence : Offence
  offender : Offender
  /-- day of the misdemeanour, `YYYYMMDD` -/
  committed : Nat
  /-- 'izazove uznemirenost i dovede u pitanje sigurnost građana' (new law čl. 25 st. 1) -/
  alarmsAndEndangers : Bool
  /-- the person is liable and the misdemeanour proved -/
  liable : Bool
  /-- limitation has run (FBiH čl. 50, 52) -/
  barred : Bool
  /-- FBiH čl. 19: no graver consequences and mitigating circumstances -/
  mitigation : Bool
  /-- FBiH čl. 27: an obviously light form, much reduced responsibility -/
  reprimandGrounds : Bool
  /-- FBiH čl. 25: the person and the circumstances justify a conditional sentence -/
  conditionalGrounds : Bool
  /-- FBiH čl. 20: the offender undid the unlawful state or made good the damage in time -/
  madeGood : Bool
  /-- the misdemeanour is a 'krivično djelo' of the treaties by its nature: a rule for everyone, a fine that punishes and deters -/
  criminalByNature : Bool
  /-- within the jurisdiction of BiH and on its territory (Convention čl. 1, Covenant čl. 2 st. 1) -/
  underJurisdiction : Bool

/-- What is decided; amounts in KM. -/
inductive Decision where
  | fine (km : Nat)
  /-- a fine determined and not executed -/
  | conditional (km : Nat)
  | reprimand
  | discontinue

/-- The day the new law entered into force. -/
def newLawInForce : Nat := 20230802

/-- Law 4/07 čl. 9 st. 2 and 3, čl. 26: lowest and highest fine. Čl. 26 has none for a responsible person. -/
def oldRange (s : Case) : Option (Nat × Nat) :=
  match s.offence, s.offender with
  | .rooms, .responsiblePerson => some (600, 1000)
  | .rooms, _ => some (1000, 2000)
  | .fireworks, .responsiblePerson => none
  | .fireworks, _ => some (500, 700)

/-- Law 6/23 čl. 32 st. 2 to 4, čl. 25 st. 1 to 3. -/
def newRange (s : Case) : Option (Nat × Nat) :=
  match s.offence, s.offender with
  | .rooms, .naturalPerson => some (200, 800)
  | .rooms, .responsiblePerson => some (500, 1000)
  | .rooms, _ => some (2000, 5000)
  | .fireworks, o =>
    if s.alarmsAndEndangers then
      match o with
      | .naturalPerson => some (200, 400)
      | .responsiblePerson => some (300, 600)
      | _ => some (500, 800)
    else none

/-- One range is lighter: neither limit is higher and one is lower. -/
def Lighter (new old : Nat × Nat) : Prop :=
  new.1 ≤ old.1 ∧ new.2 ≤ old.2 ∧ (new.1 < old.1 ∨ new.2 < old.2)

/-- 'Ako poslije izvršenja … zakon predviđa lakšu kaznu': the new law still fines the act, with a lighter range. An act it no longer fines is left out. -/
def LaterLighter (s : Case) : Prop :=
  ∃ old new, oldRange s = some old ∧ newRange s = some new ∧ Lighter new old

/-- Decisions the old law allows, with the FBiH law's ways below the lowest fine. -/
def UnderOldLaw (s : Case) : Decision → Prop
  | .fine km => ∃ r, oldRange s = some r ∧ km ≤ r.2 ∧ (r.1 ≤ km ∨ (s.mitigation = true ∧ 30 ≤ km))
  | .conditional km => s.conditionalGrounds = true ∧ s.offence = .rooms ∧ ∃ r, oldRange s = some r ∧ r.1 ≤ km ∧ km ≤ r.2
  | .reprimand => s.reprimandGrounds = true
  | .discontinue => s.madeGood = true ∧ ∃ r, oldRange s = some r ∧ r.2 ≤ 1000

/-- The offender has the benefit of the lighter penalty: at the least, no fine above the highest one of the new law. A sanction without a fine to pay is taken to give it too. -/
def BenefitOfLighter (s : Case) : Decision → Prop
  | .fine km => ∀ r, newRange s = some r → km ≤ r.2
  | _ => True

def newLaw (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnom redu i miru", gazette := "Narodne novine Hercegbosanske županije 6/23, 7/23", article }

def convention (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH 6/99 (publication of the Convention with its protocols; text not read, see notes); text read: Council of Europe / European Court of Human Rights, Bosnian translation"
    article }

def covenant (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima"
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (binds BiH by succession; Ustav BiH, Aneks I tač. 7; issue not read, see notes); text read: UN Mission in Kosovo, Bosnian translation"
    article }

/-- Čl. 47: 'Na prekršaje počinjene prije stupanja na snagu ovog Zakona primijenit će se odredbe Zakona o javnom redu i miru (… 4/07).' For a liable person, a misdemeanour the old law
fines, not barred by limitation. -/
def keepsOldLaw : Norm Case Decision where
  source := newLaw "čl. 47"
  enacted := newLawInForce
  scope s := s.committed < newLawInForce ∧ s.liable = true ∧ s.barred = false ∧ (oldRange s).isSome
  deontic := .duty UnderOldLaw

/-- What both treaties ask before the milder law benefits the offender: a person under the jurisdiction of BiH, liable for an offence criminal by nature, committed before the lighter penalty
was laid down. -/
def treatyScope (s : Case) : Prop :=
  s.underJurisdiction = true ∧ s.liable = true ∧ s.criminalByNature = true ∧ s.committed < newLawInForce ∧ LaterLighter s

/-- Covenant čl. 15 st. 1, third sentence: 'Ako poslije izvršenja ovog krivičnog djela zakon predviđa lakšu kaznu, krivac treba da se koristi time.' Ustav FBiH čl. VII.3 ranks treaties
above the Federation's legislation; whether that takes in a canton's law is not said, so no `outranks` is set. -/
def covenantLighter : Norm Case Decision where
  source := covenant "čl. 15 st. 1"
  scope := treatyScope
  deontic := .duty BenefitOfLighter

/-- Convention čl. 7 st. 1, as the European Court reads it. Ustav BiH čl. II st. 2: 'Ovi akti imaju prioritet nad svim ostalim zakonima.' -/
def conventionLighter : Norm Case Decision where
  source := convention "čl. 7 st. 1"
  scope := treatyScope
  outranks src := src.rank ≠ .constitution
  deontic := .duty BenefitOfLighter

/-- A natural person, no craftsman, let a flat for prostitution on 1 June 2023; nothing mitigates it, no ground for a reprimand or a conditional sentence, and the case is not barred. -/
def witness : Case := ⟨.rooms, .naturalPerson, 20230601, false, true, false, false, false, false, false, true, true⟩

/-- The same person put on a firework display without notice, which alarmed and endangered the citizens. -/
def witnessFireworks : Case := { witness with offence := .fireworks, alarmsAndEndangers := true }

theorem old_applies : keepsOldLaw.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩

theorem old_applies_fireworks : keepsOldLaw.applies witnessFireworks :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩

theorem treaty_scope : treatyScope witness :=
  ⟨rfl, rfl, rfl, by decide, (1000, 2000), (200, 800), rfl, rfl, by unfold Lighter; decide⟩

theorem treaty_scope_fireworks : treatyScope witnessFireworks :=
  ⟨rfl, rfl, rfl, by decide, (500, 700), (200, 400), rfl, rfl, by unfold Lighter; decide⟩

/-- Rooms: at least 1.000 KM under the old law, at most 800 KM under the new one. -/
theorem no_decision (d : Decision) : ¬ (UnderOldLaw witness d ∧ BenefitOfLighter witness d) := by
  intro ⟨h, g⟩
  cases d with
  | fine km =>
    obtain ⟨r, hr, _, h⟩ := h
    have g := g (200, 800) rfl
    cases hr
    rcases h with h | ⟨h, _⟩
    · simp only at h g; omega
    · cases h
  | conditional km => cases h.1
  | reprimand => cases h
  | discontinue => cases h.1

/-- Fireworks: at least 500 KM under the old law, at most 400 KM under the new one. -/
theorem no_decision_fireworks (d : Decision) : ¬ (UnderOldLaw witnessFireworks d ∧ BenefitOfLighter witnessFireworks d) := by
  intro ⟨h, g⟩
  cases d with
  | fine km =>
    obtain ⟨r, hr, _, h⟩ := h
    have g := g (200, 400) rfl
    cases hr
    rcases h with h | ⟨h, _⟩
    · simp only at h g; omega
    · cases h
  | conditional km => cases h.1
  | reprimand => cases h
  | discontinue => cases h.1

theorem other_order (t : Norm Case Decision) (hj : t.source.jurisdiction = .state) (hy : ¬ t.yields keepsOldLaw.source) :
    ¬ Settled keepsOldLaw t ∧ ¬ Settled t keepsOldLaw :=
  unsettled_of_order_ne (by rw [hj]; simp [keepsOldLaw, newLaw]) id hy

/-- The witness let a flat for prostitution two months before the new law. Čl. 47 has the court fine under the law of 2007, 1.000 KM at the least; the new law stops at 800 KM for the same act
of the same person, and the Covenant gives the offender the benefit of that. No decision does both, and nothing orders a cantonal law and a treaty by *specialis* or *posterior*. -/
theorem conflict : GenuineConflict keepsOldLaw covenantLighter :=
  ⟨witness, ⟨old_applies, Norm.applies_of_no_exceptions rfl treaty_scope, no_decision⟩, other_order _ rfl id⟩

/-- The same against the Convention as the European Court reads it. -/
theorem conflict_convention : GenuineConflict keepsOldLaw conventionLighter :=
  ⟨witness, ⟨old_applies, Norm.applies_of_no_exceptions rfl treaty_scope, no_decision⟩, other_order _ rfl id⟩

/-- The firework display (old čl. 26, new čl. 25 st. 1). -/
theorem conflict_fireworks : GenuineConflictAt keepsOldLaw covenantLighter witnessFireworks ∧ GenuineConflictAt keepsOldLaw conventionLighter witnessFireworks :=
  ⟨⟨⟨old_applies_fireworks, Norm.applies_of_no_exceptions rfl treaty_scope_fireworks, no_decision_fireworks⟩, other_order _ rfl id⟩,
    ⟨⟨old_applies_fireworks, Norm.applies_of_no_exceptions rfl treaty_scope_fireworks, no_decision_fireworks⟩, other_order _ rfl id⟩⟩

/-- The Convention is the norm to apply (Ustav BiH čl. II st. 2). -/
theorem convention_prevails : Prevails conventionLighter keepsOldLaw witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl treaty_scope, old_applies, ⟨.superior, Or.inr (Or.inr (by simp [conventionLighter, keepsOldLaw, newLaw])), id⟩, ?_⟩
  intro β h
  cases β with
  | specialis => cases h.1
  | posterior => cases h.1
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · cases h
    · cases h
    · exact h
  | express =>
    rcases h with h | ⟨h, _⟩
    · exact h
    · exact h

/-! ## Controls -/

/-- If the treaties reached only what the law calls a crime, no misdemeanour would fall under them. -/
theorem no_collision_if_only_crimes {s : Case} (h : s.criminalByNature = false) :
    ¬ Collide keepsOldLaw covenantLighter s ∧ ¬ Collide keepsOldLaw conventionLighter s := by
  constructor <;> (intro hc; have := hc.2.1.1.2.2.1; rw [h] at this; cases this)

/-- Convention čl. 7 st. 1 on its printed words: no penalty heavier than the one at the time of the act, the old law's. -/
def conventionPrinted : Norm Case Decision :=
  { conventionLighter with
    scope := fun s => s.underJurisdiction = true ∧ s.liable = true ∧ s.criminalByNature = true
    deontic := .duty fun s d => ∀ km, d = .fine km → ∀ r, oldRange s = some r → km ≤ r.2 }

/-- On those words the old law's lowest fine meets both. -/
theorem no_collision_on_printed_convention (s : Case) : ¬ Collide keepsOldLaw conventionPrinted s := by
  intro ⟨h, _, hc⟩
  obtain ⟨r, hr⟩ := Option.isSome_iff_exists.mp h.1.2.2.2
  have hle : r.1 ≤ r.2 := by
    rcases s with ⟨o, p, _⟩
    cases o <;> cases p <;> simp [oldRange] at hr <;> subst hr <;> decide
  refine hc (.fine r.1) ⟨⟨r, hr, hle, Or.inl (Nat.le_refl _)⟩, ?_⟩
  intro km hk r' hr'
  cases hk
  rw [hr] at hr'
  cases hr'
  exact hle

/-- With mitigating circumstances a fine of 200 KM meets both laws. -/
theorem mitigation_meets_both : UnderOldLaw { witness with mitigation := true } (.fine 200) ∧ BenefitOfLighter { witness with mitigation := true } (.fine 200) :=
  ⟨⟨(1000, 2000), rfl, by decide, Or.inr ⟨rfl, by decide⟩⟩, fun r h => by cases h; decide⟩

/-- A legal person or a craftsman who lets rooms gets no lighter penalty from the new law, so the treaties ask nothing. -/
theorem not_lighter_for_business {s : Case} (ho : s.offence = .rooms) (hp : s.offender = .legalPerson ∨ s.offender = .craftsman) : ¬ LaterLighter s := by
  intro ⟨old, new, h1, h2, h3⟩
  rcases hp with hp | hp <;> simp [oldRange, newRange, ho, hp] at h1 h2 <;> subst h1 <;> subst h2 <;> exact absurd h3.1 (by decide)

/-- A misdemeanour committed under the new law is outside čl. 47. -/
theorem not_after_new_law {s : Case} (h : newLawInForce ≤ s.committed) : ¬ keepsOldLaw.applies s :=
  fun ha => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le ha.1.1 h)

end BihLaw.Findings.Bih2989CrossCheck
