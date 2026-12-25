import BihLaw.Defeasible

/-!
# BIH-2144: interrupting the proceedings when the accused falls mentally ill (rejected)

FBiH Zakon o krivičnom postupku.

* čl. 221: 'Kad se u toku krivičnog postupka utvrdi da je osumnjičeni, odnosno optuženi po učinjenom krivičnom djelu obolio od kakvog duševnog oboljenja, rješenjem
  će se prekinuti krivični postupak (član 409.).'
* čl. 409 st. 1: 'Ako je kod optuženog nakon učinjenja krivičnog djela nastupila takva duševna bolest da nije sposoban učestvovati u postupku, sud će rješenjem,
  nakon psihijatrijskog vještačenja, prekinuti postupak …' St. 2: 'Kada se zdravstveno stanje optuženog poboljša u mjeri da je sposoban učestvuje u postupku,
  krivični postupak će se nastaviti.'

**The decision: čl. 221 announces čl. 409.** The interruption it orders is the one of 'član 409.', the only article that says how it is ordered, what becomes of the
accused and when it ends. The law puts an article in brackets for the provision that governs the thing just named ('vijeće (član 25. stav 6.)', čl. 58, 95, 148).
The neighbouring čl. 220 does the same for insanity at the time of the offence ('u skladu s članom 410.'). čl. 124 st. 1 has the expert asked whether the person
'zbog duševnih smetnji nije sposoban učestvovati u postupku', the condition of čl. 409 again. So čl. 221 takes over the condition that the illness makes
the person unable to take part; its own addition is that it also names the suspect. With that condition it never governs a person who is able (`not_genuine_resume`,
`not_genuine_contrast`).

**Read alone it would give way.** As an order to interrupt for any illness, čl. 221 is the general rule, and what čl. 409 says of an accused who is able to take
part, expressly (st. 2) or by contrast (st. 1), is strictly narrower: *lex specialis* settles both pairs (`settled_resume_if_independent`,
`settled_contrast_if_independent`).
-/

namespace BihLaw.Findings.Bih2144

open BihLaw

/-- Criminal proceedings against a person. -/
structure Situation where
  /-- 'optuženi' (čl. 21 b); otherwise 'osumnjičeni' -/
  accused : Bool
  /-- Fell mentally ill after the offence. -/
  fellIll : Bool
  /-- The proceedings were interrupted because the illness made the person unable to take part (čl. 409 st. 1). -/
  interrupted : Bool
  /-- 'sposoban učestvovati u postupku', now -/
  able : Bool
  deriving Repr

inductive Step where
  | interrupt
  | goOn
  deriving DecidableEq, Repr

/-- The law of 35/03 as amended to 74/20 (amendments applied in `corpus/`, no official consolidated text). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

/-- čl. 221 as an announcement of čl. 409: the illness came after the offence and the person is unable to take part. -/
def announced : Norm Situation Step :=
  { source := src "čl. 221", enacted := 20030801
    scope := fun s => s.fellIll = true ∧ s.able = false
    deontic := .duty fun _ c => c = .interrupt }

/-- čl. 221 read alone: any mental illness after the offence. -/
def independent : Norm Situation Step :=
  { announced with scope := fun s => s.fellIll = true }

/-- čl. 409 st. 2: the interrupted proceedings against an accused who is able again go on. -/
def resume : Norm Situation Step :=
  { source := src "čl. 409 st. 2", enacted := 20030801
    scope := fun s => s.accused = true ∧ s.fellIll = true ∧ s.interrupted = true ∧ s.able = true
    deontic := .duty fun _ c => c = .goOn }

/-- čl. 409 st. 1 by contrast: an accused whose illness leaves them able to take part is tried without an interruption. -/
def contrast : Norm Situation Step :=
  { source := src "čl. 409 st. 1", enacted := 20030801
    scope := fun s => s.accused = true ∧ s.fellIll = true ∧ s.able = true
    deontic := .duty fun _ c => c = .goOn }

theorem not_genuine_resume : ¬ GenuineConflict announced resume := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h := ha.1.2
  rw [hb.1.2.2.2] at h
  exact Bool.noConfusion h

theorem not_genuine_contrast : ¬ GenuineConflict announced contrast := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h := ha.1.2
  rw [hb.1.2.2] at h
  exact Bool.noConfusion h

/-- An accused whose illness makes them unable to take part. -/
def unable : Situation := { accused := true, fellIll := true, interrupted := false, able := false }

/-- Control, the reading not taken: čl. 409 st. 2 is narrower than čl. 221 read alone and prevails. -/
theorem settled_resume_if_independent : Settled resume independent :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.2.1, unable, rfl, fun h => Bool.noConfusion h.2.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: so is what čl. 409 st. 1 says by contrast. -/
theorem settled_contrast_if_independent : Settled contrast independent :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.2.1, unable, rfl, fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2144
