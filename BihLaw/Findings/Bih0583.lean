import BihLaw.Defects

/-!
# BIH-0583: the Expert Council gives its opinion on the director's draft staffing rulebook "najkasnije u roku od 30 dana od dana održavanja konstituirajuće sjednice" (state Zakon o lijekovima i medicinskim sredstvima čl. 137)

Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH 58/08, published 21 July 2008; in force "osmog dana
od dana objavljivanja", čl. 142: 29 July 2008; no amending act found, `meta.json`). Formalized in MH-648.

čl. 137: "Direktor Agencije je dužan, u roku od 30 dana od imenovanja, utvrditi Prijedlog pravilnika o unutrašnjoj
organizaciji i sistematizaciji radnih mjesta Agencije i bez odgađanja ga podnijeti na mišljenje Stručnom vijeću.
Stručno vijeće dat će mišljenje najkasnije u roku od 30 dana od dana održavanja konstituirajuće sjednice. Direktor će
podnijeti Prijedlog pravilnika, zajedno s mišljenjem Stručnog vijeća, na saglasnost Vijeću ministara BiH."
čl. 136 st. 1: "Vijeće ministara BiH će, u roku od 60 dana od dana stupanja na snagu ovog Zakona, imenovati direktora,
zamjenika direktora Agencije i članove Stručnog vijeća Agencije." St. 2: "Stručno vijeće održat će konstituirajuću
sjednicu najkasnije 30 dana od dana imenovanja." čl. 17 st. 4: "Direktora i zamjenika imenuje Vijeće ministara BiH, na
prijedlog Stručnog vijeća …".

The council's period runs from its own constituent session, not from receipt of the draft; the director's runs from
his appointment, which comes on the council's proposal and so after the council has met. When the director is
appointed, or lawfully submits the draft, more than 30 days after the constituent session, the council can give no
opinion on the draft within its period: the draft does not exist until after the period has run (as BIH-0143 and
BIH-0440: a time limit that ends before the duty's object exists).

Modelling choices.
* Days are counted from the law's entry into force (day 0). A situation gives the day the council's members are
  appointed, the day of the constituent session, the day the director is appointed and the day the draft is
  submitted to the council. Conduct: the day the council gives its opinion.
* Scope (the second sentence of čl. 137): the council has held its constituent session and the director has submitted
  the draft for its opinion (on or after his appointment). No exception is written elsewhere.
* Compliant: an opinion given on the draft, so not before the day it is submitted (first sentence: the draft is
  submitted "na mišljenje"), and no later than 30 days after the constituent session. Counting the last day in or out
  changes nothing: the witness misses the period by four weeks.
* `Lawful` collects the other deadlines and the order čl. 17 st. 4 implies (the director appointed on the constituted
  council's proposal, so not before its constituent session), to show the witness breaks no other rule; the defect
  theorem does not use it.
-/

namespace BihLaw.Findings.Bih0583

open BihLaw

/-- The Agency's constitution, in days from the law's entry into force. -/
structure Situation where
  /-- the Council of Ministers appoints the members of the Expert Council -/
  membersAppointed : Nat
  /-- the Expert Council holds its constituent session -/
  session : Nat
  /-- the Council of Ministers appoints the director -/
  directorAppointed : Nat
  /-- the director submits the draft staffing rulebook to the Expert Council for its opinion -/
  draftSubmitted : Nat
  deriving Repr

/-- The other rules of the transitional provisions, met. -/
def Lawful (s : Situation) : Prop :=
  s.membersAppointed ≤ 60 ∧ s.directorAppointed ≤ 60 ∧            -- čl. 136 st. 1
  s.membersAppointed ≤ s.session ∧ s.session ≤ s.membersAppointed + 30 ∧  -- čl. 136 st. 2
  s.session ≤ s.directorAppointed ∧                              -- čl. 17 st. 4, on the council's proposal
  s.directorAppointed ≤ s.draftSubmitted ∧ s.draftSubmitted ≤ s.directorAppointed + 30  -- čl. 137, first sentence

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

/-- čl. 137, second sentence (quoted in the module header), read with the first.

Conditions encoded: the constituent session has been held (after the members' appointment) and the director has
submitted the draft for the council's opinion (after his appointment). Compliant (conduct: the day of the opinion):
not before the draft is submitted, and no later than 30 days after the constituent session. -/
def giveOpinion : Norm Situation Nat :=
  { source := src "čl. 137",
    enacted := 20080729,
    scope := fun s => s.membersAppointed ≤ s.session ∧ s.directorAppointed ≤ s.draftSubmitted,
    deontic := .duty fun s d => s.draftSubmitted ≤ d ∧ d ≤ s.session + 30 }

/-- The witness: the members are appointed on day 10 and meet on day 11; the Council of Ministers appoints the
director on the council's proposal on day 45, within its 60 days; the director submits the draft on day 70, within
his 30 days. The council's period ended on day 41. -/
def witness : Situation :=
  { membersAppointed := 10, session := 11, directorAppointed := 45, draftSubmitted := 70 }

theorem witness_lawful : Lawful witness := by
  unfold Lawful witness
  decide

/-- No day is both on or after day 70 and on or before day 41: the council cannot give its opinion on the draft within
its period, in a situation the article governs. -/
theorem defect : ImpossibleDuty giveOpinion := by
  refine (impossibleDuty_iff (n := giveOpinion) rfl).2 ⟨witness, ⟨⟨by decide, by decide⟩, by simp [giveOpinion]⟩, ?_⟩
  intro d ⟨h1, h2⟩
  simp only [witness] at h1 h2
  omega

/-- Control: with the director appointed on the day of the constituent session and submitting the draft within his
30 days, the council can always answer in time (on the day it receives the draft). -/
theorem meetable_same_day (s : Situation) (hd : s.directorAppointed = s.session)
    (hs : s.draftSubmitted ≤ s.directorAppointed + 30) :
    ∃ d, s.draftSubmitted ≤ d ∧ d ≤ s.session + 30 :=
  ⟨s.draftSubmitted, Nat.le_refl _, by omega⟩

end BihLaw.Findings.Bih0583
