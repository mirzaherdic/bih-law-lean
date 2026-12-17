import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0315 (rejected): pupil prevented by illness from taking the matura in the following school year: an exception to the loss of regular status, who may sit after the illness (RS Zakon o srednjem obrazovanju i vaspitanju čl. 77 st. 7–9) vs a pupil who has not passed the matura in that year loses regular status, without exception (Pravilnik o sadržaju i načinu polaganja maturskog ispita u muzičkim školama čl. 17 st. 4–5)

Zakon o srednjem obrazovanju i vaspitanju (Republika Srpska; Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26; amendments applied by hand in `corpus/`, not an official consolidated text) and the Minister's Правилник
о садржају и начину полагања матурског испита у музичким школама (Službeni glasnik Republike Srpske 34/25, the
Ministry's own copy; not amended), adopted under čl. 80 st. 12 of the law. Decided in MH-493, the twin of BIH-0314
(gymnasium).

Law čl. 77 st. 6: 'U slučaju da učenik ne položi ispit ni u roku iz stava 4. ovog člana, može nastaviti školovanje kao
vanredni učenik, u skladu sa članom 97. stav 3. tačka 3) ovog zakona.'
Law čl. 77 st. 7: 'Ako učenik ne položi ispit ni u roku iz stava 6. ovog člana, gubi status redovnog učenika.'
Law čl. 77 st. 8: 'Izuzetak od stava 7. ovog člana je učenik koji je zbog bolesti ili drugog opravdanog razloga
spriječen da pristupi polaganju ispita u narednoj školskoj godini.'
Law čl. 77 st. 9: 'Učenik iz stava 8. ovog člana može polagati ispit po prestanku bolesti zbog koje je bio spriječen da
pristupi polaganju ispita.'
Law čl. 86 st. 1: 'Učenik gubi status redovnog učenika: 1) završavanjem obrazovanja, 2) ispisivanjem iz škole,
3) isključenjem iz škole, 4) napuštanjem škole, 5) kada izgubi pravo na redovno školovanje.' St. 3: 'Postupak i uslovi
za utvrđivanje prestanka statusa redovnog učenika utvrđuju se aktima škole.'
Rulebook čl. 2 st. 1: 'Матурски испит полажу редовни и ванредни ученици који су успјешно завршили четврти разред
музичке школе.'
Rulebook čl. 17 st. 4: 'У случају да ученик не положи испит ни у року из става 2. овог члана, може наставити
школовање као ванредни ученик, у складу са Законом …'; st. 5: 'Уколико ученик не положи матурски испит ни
у року из става 4. овог члана, губи статус редовног ученика.'

Why rejected.
* **The law's loss of status does not govern the excepted pupil.** čl. 77 st. 8 is an exception to st. 7 and nothing
  more: where it holds, st. 7 does not apply (`law_silent`), and a defeated norm collides with nothing
  (`not_genuine_of_defeated`). Where st. 7 does apply, it and rulebook čl. 17 st. 5 ask for the same entry
  (`record_compatible`). No provision of the law says that the excepted pupil *keeps* regular status: čl. 86 st. 1 lists
  how status is lost, and its st. 3 leaves the conditions for establishing the end of regular status to the school's
  acts, so the law does not close the list against other acts.
* **The law's positive rule, čl. 77 st. 9, is not touched by the rulebook's loss of status.** St. 9 lets the pupil sit
  the examination after the illness. Rulebook čl. 17 st. 5 changes his status, not his admission; the rulebook admits
  vanredni pupils to the matura (čl. 2 st. 1), and its own čl. 17 st. 4 has the pupil who failed in June and August
  continue as a vanredni pupil. Admitting him after the illness and recording the end of regular status honour both
  (`jointly_honoured`); the rulebook's admission rule and st. 9 are two permissions, which never collide
  (`admission_compatible`).
* **What the candidate would need.** Only if the law were read as a positive rule that the excepted pupil keeps regular
  status (čl. 86 st. 1 as a closed list, with st. 7–8 as the only ground and its exception) would the rulebook collide,
  and then genuinely (`conflict_if_status_kept`, bylaw against law). The law writes no such rule; on the method's
  reading of exceptions (`docs/method.md`, "Exceptions") the pair does not collide.
-/

namespace BihLaw.Findings.Bih0315

/-- A final-year pupil of a music school who failed the matura (or part of it) in June and in August. -/
structure Pupil where
  /-- Did not pass the matura in the June and August periods (law čl. 77 st. 4–6; rulebook čl. 17 st. 2, 4). -/
  failedJuneAugust : Bool
  /-- Did not pass it in the following school year either (law čl. 77 st. 7; rulebook čl. 17 st. 5). -/
  notPassedNextYear : Bool
  /-- Was prevented by illness or another justified reason from sitting in the following school year (law čl. 77
  st. 8). -/
  prevented : Bool
  /-- The illness that prevented him has ended (law čl. 77 st. 9). -/
  illnessEnded : Bool
  deriving Repr

/-- What the school records about his status. -/
inductive Record where
  | regularEnded
  | regularKept
  deriving DecidableEq, Repr

/-- Whether the school admits him to sit the matura. -/
inductive Admission where
  | admitted
  | refused
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article := article }

def rulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о садржају и начину полагања матурског испита у музичким школама",
    gazette := "Službeni glasnik Republike Srpske 34/25", article := article }

/-- Law čl. 77 st. 7: "Ako učenik ne položi ispit ni u roku iz stava 6. ovog člana, gubi status redovnog učenika."
Exception, st. 8: "Izuzetak od stava 7. ovog člana je učenik koji je zbog bolesti ili drugog opravdanog razloga
spriječen da pristupi polaganju ispita u narednoj školskoj godini."

Conditions encoded: failed in June and August and did not pass in the following school year. Compliant: the end of
regular status is recorded. -/
def lawLoss : Norm Pupil Record :=
  { source := law "čl. 77 st. 7"
    scope := fun p => p.failedJuneAugust = true ∧ p.notPassedNextYear = true
    exceptions := [{ source := law "čl. 77 st. 8", holds := fun p => p.prevented = true }]
    deontic := .duty fun _ r => r = .regularEnded }

/-- Rulebook čl. 17 st. 5: "Уколико ученик не положи матурски испит ни у року из става 4. овог члана, губи статус редовног
ученика." (st. 4: the following school year, as a vanredni pupil).

Conditions encoded: failed in June and August and did not pass in the following school year; no exception. Compliant:
the end of regular status is recorded. -/
def rulebookLoss : Norm Pupil Record :=
  { source := rulebook "čl. 17 st. 5"
    scope := fun p => p.failedJuneAugust = true ∧ p.notPassedNextYear = true
    deontic := .duty fun _ r => r = .regularEnded }

/-- Law čl. 77 st. 9: "Učenik iz stava 8. ovog člana može polagati ispit po prestanku bolesti zbog koje je bio
spriječen da pristupi polaganju ispita."

Conditions encoded: the pupil of st. 8 (a case of st. 7: failed in June and August, did not pass in the following year,
prevented in that year), once the illness has ended. Allows: admitting him to the examination. -/
def lawSitAfter : Norm Pupil Admission :=
  { source := law "čl. 77 st. 9"
    scope := fun p => p.failedJuneAugust = true ∧ p.notPassedNextYear = true ∧ p.prevented = true ∧
      p.illnessEnded = true
    deontic := .permission fun _ a => a = .admitted }

/-- Rulebook čl. 2 st. 1 with čl. 17 st. 4: "Матурски испит полажу редовни и ванредни ученици …" / the pupil who failed
in June and August "може наставити школовање као ванредни ученик".

Conditions encoded: failed in June and August (he continues as a vanredni pupil). Allows: admitting him. -/
def rulebookAdmits : Norm Pupil Admission :=
  { source := rulebook "čl. 2 st. 1"
    scope := fun p => p.failedJuneAugust = true
    deontic := .permission fun _ a => a = .admitted }

/-- The candidate's witness: a music performer (violin) who failed the recital of the main subject in June and August
2025, continued in 2025/26 as a vanredni pupil, could not play throughout 2025/26 because of a hand injury certified by
a doctor, and recovered in September 2026. -/
def witness : Pupil :=
  { failedJuneAugust := true, notPassedNextYear := true, prevented := true, illnessEnded := true }

/-- Where st. 8 holds, the law's loss of status does not govern the pupil. -/
theorem law_silent (p : Pupil) (h : p.prevented = true) : ¬ lawLoss.applies p :=
  Norm.not_applies_of_defeated ⟨_, List.Mem.head _, h⟩

/-- The law's loss of status and the rulebook's never collide: where both govern they ask for the same entry. -/
theorem record_compatible (p : Pupil) : ¬ Collide lawLoss rulebookLoss p := by
  intro ⟨_, _, h⟩
  exact h .regularEnded ⟨rfl, rfl⟩

/-- Hence no genuine conflict between them in any situation, the witness included. -/
theorem not_genuine_record (p : Pupil) : ¬ GenuineConflictAt lawLoss rulebookLoss p :=
  fun h => record_compatible p h.1

/-- The pair as claimed is no genuine conflict: the law's loss of status and the rulebook's collide nowhere. -/
theorem not_genuine : ¬ GenuineConflict lawLoss rulebookLoss :=
  fun ⟨p, h⟩ => record_compatible p h.1

/-- The rulebook's admission rule and st. 9 are two permissions: they never collide. -/
theorem admission_compatible (p : Pupil) : ¬ Collide lawSitAfter rulebookAdmits p :=
  fun ⟨_, _, h⟩ => h

/-- In every situation where st. 9 and rulebook čl. 17 st. 5 both govern, recording the end of regular status and
admitting the pupil honour both: the rulebook's entry is made and the admission st. 9 allows is given. -/
theorem jointly_honoured (p : Pupil) (_ : lawSitAfter.applies p) (_ : rulebookLoss.applies p) :
    ∃ r a, r = Record.regularEnded ∧ a = Admission.admitted :=
  ⟨.regularEnded, .admitted, rfl, rfl⟩

/-- The reading the candidate would need, written as a norm: čl. 86 st. 1 as a closed list with čl. 77 st. 7–8, so that
the pupil of st. 8 keeps regular status. Not a provision of the law; kept to show what the rejection turns on. -/
def statusKeptReading : Norm Pupil Record :=
  { source := law "čl. 86 st. 1 with čl. 77 st. 8 (reading, not text)"
    scope := fun p => p.failedJuneAugust = true ∧ p.notPassedNextYear = true ∧ p.prevented = true
    deontic := .duty fun _ r => r = .regularKept }

/-- On that reading the rulebook would collide with the law, and genuinely (bylaw against law). -/
theorem conflict_if_status_kept : GenuineConflict statusKeptReading rulebookLoss := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  intro r ⟨h1, h2⟩
  exact Record.noConfusion (h1.symm.trans h2)

end BihLaw.Findings.Bih0315
