import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2032 (rejected): transferring the management of public property to a public enterprise (Brčko Statute čl. 60 st. 1) vs the exclusive responsibility of the Public Property Office (čl. 49 st. 1)

Formalized in MH-1467.

Statut Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 17/08, 39/09, 40/26):
* čl. 60 st. 1, first sentence: 'Zakonom Distrikta može se propisati prijenos nadležnosti Vlade Distrikta i javne uprave na javna preduzeća koja pružaju
  usluge stanovnicima Distrikta ili koja u njihovo ime upravljaju javnim finansijskim sredstvima ili javnom imovinom.';
* second sentence: 'Nijedno javno preduzeće ne može vršiti ovlaštenja koja su ovim statutom data nekoj drugoj instituciji Distrikta.';
* čl. 49 st. 1: 'Uspostavlja se Kancelarija za upravljanje javnom imovinom koja je isključivo odgovorna za upravljanje javnom imovinom koja se nalazi
  na teritoriji Distrikta.' The Office is part of the public administration (čl. 45 st. 2 tač. d).

**Why nothing collides.** The second sentence takes out of the permission the powers the Statute itself gives another institution. If čl. 49 st. 1 gives
the Office the whole management of public property, the transfer of that management is outside the permission (`not_genuine`), which keeps its use for the
competences the Statute gives nobody by name (`still_allows`). The words 'koja … upravljaju … javnom imovinom' say which enterprises may receive
competences, not which competences may be transferred.

**Other readings.** If the second sentence is left out, čl. 49 st. 1 is the narrower rule and prevails (`settled_without_second_sentence`). If
'isključivo odgovorna' means less than every act of management, čl. 49 does not forbid the transfer, and nothing collides either.
-/

namespace BihLaw.Findings.Bih2032

/-- A competence of the Government or the public administration. -/
inductive Competence where
  /-- Managing public property, given to the Office by čl. 49 st. 1. -/
  | publicProperty
  /-- Another power the Statute itself gives an institution (collecting revenue, čl. 48). -/
  | otherByStatute
  /-- A competence regulated by District laws only (a communal service). -/
  | byLawOnly
  deriving Repr, DecidableEq

/-- Whether a District law transfers the competence to a public enterprise. -/
abbrev Transfer := Bool

def statut (article : String) : Source :=
  { jurisdiction := .brcko, rank := .constitution, act := "Statut Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09, 40/26", article := article }

/-- Čl. 60 st. 1, second sentence: 'ovlaštenja koja su ovim statutom data nekoj drugoj instituciji Distrikta'. -/
def givenByStatute : Exception Competence :=
  { source := statut "čl. 60 st. 1", holds := fun k => k = .publicProperty ∨ k = .otherByStatute }

/-- Čl. 60 st. 1, first sentence, with the second as its exception. Allowed: transferring the competence or not. -/
def mayTransfer : Norm Competence Transfer :=
  { source := statut "čl. 60 st. 1"
    scope := fun _ => True
    exceptions := [givenByStatute]
    deontic := .permission fun _ _ => True }

/-- Čl. 49 st. 1, read as strictly as possible. Compliant: the management of public property is not transferred. -/
def officeOnly : Norm Competence Transfer :=
  { source := statut "čl. 49 st. 1"
    scope := fun k => k = .publicProperty
    deontic := .duty fun _ t => t = false }

/-- Where čl. 49 st. 1 governs, the second sentence of čl. 60 st. 1 has already removed the permission. -/
theorem not_genuine : ¬ GenuineConflict mayTransfer officeOnly :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨givenByStatute, List.mem_singleton.2 rfl, Or.inl h.1.2.1.1⟩) h

/-- The permission is not emptied: it governs competences regulated by law only. -/
theorem still_allows : mayTransfer.applies .byLawOnly :=
  ⟨trivial, fun e he h => by
    cases List.mem_singleton.1 he
    exact h.elim (fun h => Competence.noConfusion h) (fun h => Competence.noConfusion h)⟩

/-- Control: without the second sentence the norms would meet, and čl. 49 st. 1, the narrower one, would prevail. -/
theorem settled_without_second_sentence : Settled officeOnly { mayTransfer with exceptions := [] } :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, .byLawOnly, trivial, fun h => Competence.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2032
