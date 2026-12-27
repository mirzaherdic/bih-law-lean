import BihLaw.Defeasible

/-!
# BIH-3789: deputy of the Assembly of Brčko District elected mayor: the office of deputy ends (Statut čl. 57 st. 5) vs the mandate rests (Izborni zakon BiH čl. 1.8a, 1.8b)

Formalized in MH-2477.

Statut Brčko distrikta Bosne i Hercegovine (consolidated text of 14. 1. 2010):
* čl. 57 st. 5: 'Nakon izbora gradonačelnika, prestaje mu funkcija zastupnika i vrši se njegova zamjena u skladu sa zakonima Bosne i Hercegovine i Distrikta.'
* čl. 56 st. 1: candidates for mayor 'moraju biti iz reda članova Skupštine'. čl. 22 st. 1: the Assembly 'je zakonodavno tijelo Distrikta'.

Izborni zakon Bosne i Hercegovine (technical consolidated text of May 2024):
* čl. 1.8a st. 1: 'Lice koje je izabrano u zakonodavni organ bilo kojeg nivoa vlasti u Bosni i Hercegovini može obavljati izvršnu funkciju za vrijeme trajanja njegovog
  mandata. Za vrijeme obavljanja njegove izvršne funkcije mandat lica u zakonodavnom organu ostaje u mirovanju.'
* čl. 1.1a tač. 2: executive office covers 'člana Vlade Brčko Distrikta BiH' and 'gradonačelnika'.
* čl. 1.8b st. 1: afterwards the member 'može ponovo obavljati svoj mandat, pod uslovom da podnese pisani zahtjev … najkasnije u roku od osam dana'.
* čl. 1.8c st. 1, 3: the mandate is put to rest on written request, at most once, for no less than six months.

**What ends?** 'Funkcija zastupnika' is read as the office of deputy, as čl. 26 st. 2 of the Statute uses it ('izbor između funkcije zastupnika i službe koja je nespojiva s
funkcijom zastupnika'), and 'prestaje' as an end, not a pause. An inference. If only the exercise of the office stops, nothing collides (`no_conflict_if_exercise_only`).

**'u skladu sa zakonima Bosne i Hercegovine i Distrikta'** is read with 'vrši se njegova zamjena', beside which it stands: how the deputy is replaced. Read with the end of the
office too, the Statute leaves the matter to the state law and nothing collides (`no_conflict_if_left_to_state_law`).

Čl. 1.10 st. 1 tač. 8 of the state law (a mandate ends on election to an incompatible office, 'kao što je predviđeno zakonom') does not help the Statute: it would leave čl. 1.8a, the
rule for executive office, without a case.

**Priority.** The Statute and a state law: neither the later nor the special rule orders them. Čl. 1 st. 4 of the Statute has the acts of the District agree with the state laws:
that says which rule to apply and does not settle the pair.
-/

namespace BihLaw.Findings.Bih3789

open BihLaw

/-- A person elected to a legislative body whose term is running. -/
structure Member where
  /-- The body is the Assembly of Brčko District. -/
  brckoAssembly : Bool
  /-- During the term the Assembly elected the person mayor. -/
  electedMayor : Bool
  /-- The person holds an executive office of čl. 1.1a tač. 2 now. -/
  holdsExecutive : Bool
  /-- čl. 1.8c st. 1: asked in writing that the mandate rest, and for the first time. -/
  restRequested : Bool
  /-- Months the mandate has rested. -/
  restedMonths : Nat
  /-- čl. 1.8b st. 1: asked in writing to return within eight days of the end of the executive office. -/
  returnRequested : Bool
  deriving Repr

/-- The state of the person's seat, as the election authority and the Assembly treat it. -/
inductive Status where
  | active
  /-- 'u mirovanju' -/
  | resting
  | ended
  deriving DecidableEq, Repr

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article := article }

def statuteSource : Source :=
  { jurisdiction := .brcko, rank := .constitution, act := "Statut Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)",
    article := "čl. 57 st. 5" }

/-- čl. 1.8a st. 1 with čl. 1.8c st. 1 (quoted above). -/
def mandateRests : Norm Member Status :=
  { source := stateSource "čl. 1.8a st. 1"
    scope := fun m => m.holdsExecutive = true ∧ m.restRequested = true
    deontic := .duty fun _ c => c = .resting }

/-- čl. 1.8b st. 1 with čl. 1.8c st. 3 (quoted above): after the executive office the person may take the seat up again. -/
def mayReturn : Norm Member Status :=
  { source := stateSource "čl. 1.8b st. 1"
    scope := fun m => m.holdsExecutive = false ∧ m.restRequested = true ∧ m.returnRequested = true ∧ 6 ≤ m.restedMonths
    deontic := .permission fun _ c => c = .active }

/-- Statut čl. 57 st. 5 (quoted above). It does not say that the office revives when the mayor leaves. -/
def officeEnds : Norm Member Status :=
  { source := statuteSource
    scope := fun m => m.brckoAssembly = true ∧ m.electedMayor = true
    deontic := .duty fun _ c => c = .ended }

/-- A deputy of the Assembly elected mayor, who asked that the mandate rest. -/
def mayor : Member :=
  { brckoAssembly := true, electedMayor := true, holdsExecutive := true, restRequested := true, restedMonths := 1, returnRequested := false }

/-- The same person, removed as mayor after a year, who asks within eight days to return to the Assembly. -/
def formerMayor : Member := { mayor with holdsExecutive := false, restedMonths := 12, returnRequested := true }

/-- The witness in words: while the person is mayor, the state law keeps the mandate at rest; by the Statute the office of deputy has ended. -/
theorem conflict : GenuineConflict mandateRests officeEnds :=
  ⟨mayor, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => Status.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Where it matters: the former mayor may return to the Assembly by the state law and has no seat to return to by the Statute. -/
theorem conflict_on_return : GenuineConflict mayReturn officeEnds :=
  ⟨formerMayor, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .active, rfl, fun h => Status.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The Statute read as stopping only the exercise of the office while the person is mayor. -/
def exerciseStops : Norm Member Status :=
  { officeEnds with deontic := .duty fun m c => m.holdsExecutive = true → c ≠ .active }

/-- Control: a resting mandate honours that, and so does the return after the executive office. -/
theorem no_conflict_if_exercise_only : ¬ GenuineConflict mandateRests exerciseStops ∧ ¬ GenuineConflict mayReturn exerciseStops :=
  ⟨fun ⟨_, ⟨_, _, h⟩, _⟩ => h .resting ⟨rfl, fun _ h => Status.noConfusion h⟩,
    fun ⟨_, ⟨ha, _, _, _, hn⟩, _⟩ => hn fun h => absurd (ha.1.1.symm.trans h) Bool.false_ne_true⟩

/-- 'u skladu sa zakonima Bosne i Hercegovine' read with the end of the office too: what the state law regulates is left to it. -/
def leftToStateLaw : Exception Member :=
  { source := statuteSource, holds := fun m => mandateRests.scope m ∨ mayReturn.scope m }

theorem no_conflict_if_left_to_state_law :
    ¬ GenuineConflict mandateRests { officeEnds with exceptions := [leftToStateLaw] } ∧
      ¬ GenuineConflict mayReturn { officeEnds with exceptions := [leftToStateLaw] } :=
  ⟨fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.2 leftToStateLaw (List.Mem.head _) (Or.inl ha.1),
    fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.2 leftToStateLaw (List.Mem.head _) (Or.inr ha.1)⟩

end BihLaw.Findings.Bih3789
