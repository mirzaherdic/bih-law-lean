import BihLaw.Defeasible

/-!
# BIH-3933: compulsory treatment beside a prison sentence: in the prison (state law on the execution of sanctions čl. 232 st. 1, 233 st. 1) vs in the Institute for Forensic Psychiatry, before the sentence (čl. 234 st. 1, 2)

Formalized in MH-2636.

**The articles** (Službeni glasnik BiH 22/16, official consolidated text).
* Čl. 232 st. 1: 'Mjera sigurnosti obaveznog psihijatrijskog liječenja koja se izriče uz kaznu zatvora izvršava se u zavodu u skladu s Pravilnikom koji donosi Ministarstvo pravde.'
* Čl. 233 st. 1: 'Mjera sigurnosti obaveznog liječenja od ovisnosti, izrečena uz bezuslovnu kaznu zatvora, izvršava se u zavodu u skladu s Pravilnikom koji donosi ministar pravde.'
* Čl. 234 st. 1: 'Izvršenje mjera sigurnosti iz čl. 232. i 233. ovog zakona prethodi izdržavanju kazne zatvora, odnosno prvo se izvršava mjera sigurnosti.' St. 2: 'Mjera iz stava (1) ovog člana izvršava se u Zavodu za forenzičku psihijatriju, a izuzetno u
  drugoj zdravstvenoj ustanovi i samo u slučaju nemogućnosti takvog upućivanja, lice se može privremeno uputiti u posebni forenzički odjel zavoda u kojem se izdržava kazna zatvora.'

**Who wrote what.** Čl. 232 and 233 are of the first law, 13/05 (there čl. 186, 187; in force 10. 3. 2005). Čl. 234 was added by 100/13 čl. 23 (there čl. 210a; in force 31. 12. 2013), which left čl. 232 and 233 (then čl. 209, 210) as they were. So the later text
names the two older articles and says something else about the place, without changing them.

**Readings.**
1. *'Zavod' in čl. 232 and 233 is the prison*, not the Institute for Forensic Psychiatry: 13/05 wrote 'u Zavodu', its name for the institution for the execution of sanctions of čl. 9; čl. 234 st. 2 itself sets 'Zavod za forenzičku psihijatriju' against 'zavoda u kojem se izdržava
  kazna zatvora'. If it could mean the Institute, nothing would collide: `no_collision_if_institute_is_zavod`.
2. *One act.* Provisions of one consolidated act are not ordered by date (`docs/method/formalizing.md`, "Priority data"). If the text of 2013 were taken as the later rule, it would prevail: `settled_if_later_text_prevails`. That is the main objection.
3. *Both measures together.* Čl. 234 covers the measures of čl. 232 and of čl. 233, and those two say the same, so they are compared as one rule. Compared alone, čl. 232 st. 1 would be narrower than čl. 234 and would prevail (`settled_if_measures_counted_apart`), an effect of the
  way of counting: the same would hold for čl. 233, and čl. 234 would never apply.
4. Čl. 234 st. 1 ('prethodi izdržavanju kazne zatvora') fits only a measure beside a prison sentence: community service and the suspended sentence (čl. 232 st. 2, 233 st. 2) are left out of both norms.
-/

namespace BihLaw.Findings.Bih3933

open BihLaw

inductive Measure where
  | psychiatric
  | addiction
  deriving Repr, DecidableEq

/-- A safety measure of compulsory treatment imposed by the Court of BiH. -/
structure Sentence where
  measure : Measure
  /-- imposed beside an unconditional prison sentence -/
  withPrison : Bool
  /-- the person can be sent to the Institute for Forensic Psychiatry or to another health institution -/
  referralPossible : Bool
  deriving Repr

/-- Where the measure is carried out. -/
inductive Place where
  /-- in the prison, outside a forensic ward -/
  | prison
  /-- in the special forensic ward of the prison -/
  | prisonForensicWard
  | forensicInstitute
  | otherHealthInstitution
  deriving Repr, DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera",
    gazette := "Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)", article }

/-- Čl. 232 st. 1 and 233 st. 1 (quoted above): either measure beside a prison sentence. Compliant: carried out in the prison, its forensic ward included. -/
def inPrison : Norm Sentence Place :=
  { source := law "čl. 232 st. 1, čl. 233 st. 1"
    scope := fun s => s.withPrison = true
    deontic := .duty fun _ p => p = .prison ∨ p = .prisonForensicWard }

/-- Čl. 234 st. 1, 2 (quoted above): the same measures. Compliant: the Institute; another health institution (by exception, left open here); the forensic ward only where such a referral is impossible. -/
def inInstitute : Norm Sentence Place :=
  { source := law "čl. 234 st. 1, 2"
    scope := fun s => s.withPrison = true
    deontic := .duty fun s p =>
      p = .forensicInstitute ∨ p = .otherHealthInstitution ∨ (p = .prisonForensicWard ∧ s.referralPossible = false) }

/-- Four years of prison with compulsory psychiatric treatment; the Institute has a free place. -/
def witness : Sentence := { measure := .psychiatric, withPrison := true, referralPossible := true }

theorem clash (s : Sentence) (h : s.referralPossible = true) (p : Place) :
    ¬ ((p = .prison ∨ p = .prisonForensicWard) ∧
      (p = .forensicInstitute ∨ p = .otherHealthInstitution ∨ (p = .prisonForensicWard ∧ s.referralPossible = false))) := by
  cases p <;> simp [h]

theorem unsettled : ¬ Settled inPrison inInstitute ∧ ¬ Settled inInstitute inPrison :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: the Court of BiH sentences a person to four years of prison and compulsory psychiatric treatment, and the Institute for Forensic Psychiatry has a free place. The measure stands beside a prison sentence, so čl. 232 st. 1 has it carried out in the prison;
it is a measure of čl. 232 beside a prison sentence, so čl. 234 has it carried out in the Institute. No place is both. -/
theorem conflict : GenuineConflict inPrison inInstitute :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, clash witness rfl⟩, unsettled⟩

/-! ## Controls -/

/-- Where no referral is possible, the forensic ward of the prison meets both. -/
theorem no_collision_without_referral (s : Sentence) (h : s.referralPossible = false) : ¬ Collide inPrison inInstitute s := by
  intro ⟨_, _, hc⟩
  exact hc .prisonForensicWard ⟨Or.inr rfl, Or.inr (Or.inr ⟨rfl, h⟩)⟩

/-- Reading 1: 'zavod' as any institution that takes in the convicted, the Institute included. -/
def inPrisonWide : Norm Sentence Place :=
  { inPrison with deontic := .duty fun _ p => p ≠ .otherHealthInstitution }

theorem no_collision_if_institute_is_zavod (s : Sentence) : ¬ Collide inPrisonWide inInstitute s := by
  intro ⟨_, _, hc⟩
  exact hc .forensicInstitute ⟨fun h => Place.noConfusion h, Or.inl rfl⟩

/-- Reading 2: each text dated by the act that wrote it, 13/05 and 100/13, as if they were two acts. -/
def inPrison2005 : Norm Sentence Place :=
  { inPrison with enacted := 20050310 }

def inInstitute2013 : Norm Sentence Place :=
  { inInstitute with
    enacted := 20131231
    source := { law "čl. 234 st. 1, 2" with act := "Zakon o izmjenama i dopunama (100/13)" } }

theorem settled_if_later_text_prevails : Settled inInstitute2013 inPrison2005 := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β hp => ?_⟩
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ ⟨hb, ha⟩ => ha hb
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Rank.noConfusion h
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Reading 3: čl. 232 st. 1 alone. -/
def psychiatricInPrison : Norm Sentence Place :=
  { inPrison with source := law "čl. 232 st. 1", scope := fun s => s.withPrison = true ∧ s.measure = .psychiatric }

theorem settled_if_measures_counted_apart : Settled psychiatricInPrison inInstitute :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { measure := .addiction, withPrison := true, referralPossible := true }, rfl, fun h => Measure.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3933
