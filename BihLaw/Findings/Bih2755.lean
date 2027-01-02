import BihLaw.Defeasible

/-!
# BIH-2755: new entry after a professional ban (FBiH Zakon o advokaturi čl. 44 st. 2) vs no new entry after a conviction that makes unworthy (čl. 44 st. 1, čl. 7 st. 2)

Formalized in MH-1979 from the Parliament's text of the law as adopted (1/25; the gazette page was not read).

**The text.**
* Čl. 44 st. 1: 'Advokat ne može biti ponovo upisan u Imenik advokata ako je osuđen za krivično djelo koje ga čini nedostojnim u skladu sa članom 7. ovog zakona ili kome je izrečena disciplinska mjera trajnog
  gubitka prava na obavljanje advokature.'
* Čl. 7 st. 2: 'Nije dostojna za obavljanje advokature osoba kojoj je pravosnažnom presudom utvrđena krivnja za krivično djelo povezano s njezinim radom u advokaturi, pravosudnim ili organima uprave.'
* Čl. 44 st. 2: 'Ukoliko je advokatu prestalo pravo na obavljanje advokatske djelatnosti na osnovu mjere sigurnosti ili disciplinske mjere, on stiče pravo podnošenja zahtjeva za ponovni upis istekom roka na koji
  je mjera izrečena.'
* Krivični zakon FBiH čl. 76 st. 1: the ban on a profession may be imposed on one 'koji je počinio krivično djelo vezano uz svoj poziv, djelatnost ili dužnost'. So each lawyer with this measure is in čl. 7 st. 2
  (`Former.measure_is_convicted`).
* Krivični zakon čl. 125 st. 1 c: a conviction to prison of up to one year is erased three years after the sentence is served; st. 6: not while the security measure lasts; st. 7: the person then counts as not convicted; čl. 76 st. 2: the ban lasts one to ten years.

**Modelling choices.**
* Situation: a former lawyer who meets every other condition for entry. Conduct: entered again or not. The second case of st. 1 (a permanent disciplinary measure) is left out: BIH-2756.
* The bar is taken to end when the conviction is erased, so the conflict is claimed for the time before only.
* **What st. 2 gives** (`Right`). Taken here: entry is open again, as in st. 3 ('može zahtijevati ponovni upis … kada prestanu razlozi'). By its words alone st. 2 gives the right to apply; an application that must be refused
  honours both paragraphs. Against that reading: after a short ban the right then arises years before it can succeed. For it: after a ban longer than the period for erasure the conviction can be erased as soon as the
  ban ends (čl. 125 st. 6), and the application can succeed at once. An inference.
* ***Specialis***: st. 2 as written also covers disciplinary measures, so the conditions cross. Its half on the security measure taken alone is narrower than st. 1 and would prevail (`settled_if_measure_alone`).
  No words decide between the two comparisons.
-/

namespace BihLaw.Findings.Bih2755

open BihLaw

/-- A former lawyer who again meets the other conditions of čl. 6. -/
structure Former where
  /-- A final judgment found guilt for an offence of čl. 7 st. 1 or 2, and the conviction is not erased. -/
  convicted : Bool
  /-- The right ended by a security measure whose period has run out, before the conviction was erased. -/
  securityMeasureOver : Bool
  /-- The right ended by a disciplinary measure whose period has run out. -/
  disciplinaryMeasureOver : Bool
  /-- Krivični zakon čl. 76 st. 1 with čl. 7 st. 2: a security measure rests on such a conviction. -/
  measure_is_convicted : securityMeasureOver = true → convicted = true

inductive Conduct where
  | enter
  | refuse
  deriving DecidableEq, Repr

inductive Right where
  /-- Entry is open again. -/
  | entry
  /-- Only an application may be made; whether it succeeds is for other provisions. -/
  | applicationOnly
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o advokaturi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/25", article }

/-- Čl. 44 st. 2 (quoted above). Conditions: the right ended by a security or a disciplinary measure, and its period has run out. -/
def newEntry (r : Right) : Norm Former Conduct :=
  { source := src "čl. 44 st. 2"
    scope := fun s => s.securityMeasureOver = true ∨ s.disciplinaryMeasureOver = true
    deontic := .permission fun _ c => r = .entry ∧ c = .enter }

/-- Čl. 44 st. 1, first case, with čl. 7 (quoted above). Condition: a conviction that makes unworthy. -/
def bar : Norm Former Conduct :=
  { source := src "čl. 44 st. 1"
    scope := fun s => s.convicted = true
    deontic := .duty fun _ c => c = .refuse }

/-- A lawyer sentenced to one year in prison for keeping a client's money, with a ban on practice for one year. The ban runs out a year after release, the conviction is erased three years after it; this is the time between. -/
def witness : Former :=
  { convicted := true, securityMeasureOver := true, disciplinaryMeasureOver := false, measure_is_convicted := fun _ => rfl }

/-- A lawyer after a disciplinary ban, never convicted. -/
def disciplined : Former :=
  { convicted := false, securityMeasureOver := false, disciplinaryMeasureOver := true, measure_is_convicted := fun h => Bool.noConfusion h }

/-- A lawyer convicted of corruption, without any measure. -/
def convictedOnly : Former :=
  { convicted := true, securityMeasureOver := false, disciplinaryMeasureOver := false, measure_is_convicted := fun h => Bool.noConfusion h }

theorem collide : Collide (newEntry .entry) bar witness :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl rfl,
    .enter, ⟨rfl, rfl⟩, fun h => Conduct.noConfusion h⟩

/-- The witness in words: the ban has run out, so čl. 44 st. 2 opens entry again; the conviction that carried the ban shuts it by čl. 44 st. 1. Each paragraph has other cases, both stand in one act and no clause orders
them. -/
theorem conflict : GenuineConflict (newEntry .entry) bar :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := disciplined) (Or.inr rfl) (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := convictedOnly) rfl (fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls and readings not taken -/

/-- If st. 2 gives only the right to apply, a refusal honours both. -/
theorem no_conflict_if_application_only : ¬ GenuineConflict (newEntry .applicationOnly) bar := by
  intro ⟨_, hg⟩
  obtain ⟨_, hp, _⟩ := hg.1.2.2
  exact Right.noConfusion hp.1

/-- St. 2 cut down to the security measure. -/
def newEntryMeasure : Norm Former Conduct :=
  { newEntry .entry with scope := fun s => s.securityMeasureOver = true }

/-- The security measure alone against st. 1: every case of the one is a case of the other, so st. 2 is the special rule and prevails. -/
theorem settled_if_measure_alone : Settled newEntryMeasure bar :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => t.measure_is_convicted h, convictedOnly, rfl, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Without the conviction, or once it is erased, the bar is gone. -/
theorem no_collision_without_conviction (r : Right) (s : Former) (h : s.convicted = false) : ¬ Collide (newEntry r) bar s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

end BihLaw.Findings.Bih2755
