import BihLaw.Defeasible

/-!
# BIH-1896: refugee's travel document while proceedings to end or revoke the status have only been started: a right of a refugee (state Zakon o azilu čl. 78 st. 2) vs refused (rulebook 65/16 čl. 7 tač. c)

Formalized in MH-1391. The application type and the law's right defined here are used by BIH-1897 too.

Zakon o azilu (11/16, 16/16; in force 27. 2. 2016).
* Čl. 78 st. 2: 'izbjeglica ima pravo … na putnu ispravu u skladu s članom 75. ovog zakona.' St. 3: access to it 'osigurava Ministarstvo'.
* Čl. 75: on the application of a foreigner 'kome je konačnom odlukom iz člana 41. (1) a) ovog zakona priznat status izbjeglice u BiH Ministarstvo može izdati putnu ispravu'.
* Čl. 2 tač. e: a refugee is a person whose status the Ministry has recognised. Čl. 54: the status ends by a decision (st. 1), against which a court action may be
  brought; 'Tužba odgađa izvršenje rješenja' (st. 3).

Zakon o putnim ispravama (ZPI; it covers the refugees' document, čl. 4 st. 3).
* Čl. 3 st. 2: recognised refugees 'imaju pravo na putnu ispravu za izbjeglice … u skladu s ovim Zakonom i Zakonom o kretanju i boravku stranaca i azilu'.
* Čl. 21 st. 1, 2: the grounds of refusal; čl. 25a st. 2: a protective measure banning the issue for up to two years.

Pravilnik o putnoj ispravi za izbjeglice (65/16; in force 10. 9. 2016) čl. 7: 'Ministarstvo će odbiti zahtjev za izdavanje putne isprave u sljedećim slučajevima: …
c) ako je u slučaju podnosioca zahtjeva pokrenut postupak prestanka ili ukidanja izbjegličkog statusa;'.

**The readings.**
* *'Može izdati' (čl. 75) against 'ima pravo' (čl. 78 st. 2).* Two provisions of two laws call the document a right and čl. 78 st. 3 obliges the Ministry to secure it, so čl. 75
  is read as naming who issues it, on whose application and for how long. If 'može' did leave the Ministry of Security a discretion, the law would still allow it to issue
  the document in the case in which the rulebook, an act of another ministry, orders a refusal. `conflict` is therefore proved for both readings.
* *May the bylaw add the ground?* Čl. 81 st. 2 covers 'formu, sadržaj, potrebne dokumente …, postupanje kod izdavanja i druga tehnička pitanja'. A ground on which a refugee
  gets no document is not such a matter (the same reading as BIH-1891, MH-1390). ZPI čl. 22 ('ili iz drugih razloga') gives an appeal and creates no ground.
* *What the law attaches to the proceedings.* Nothing before they end. The rulebook itself has an issued document given up or seized only once the status has ended (čl. 11 st. 2,
  12 st. 4), and čl. 12 st. 1 tač. c leaves tač. c of čl. 7 out.
* The refugee's own request can start the proceedings too (čl. 54 st. 1); a person who has expressly renounced the status is not the case claimed.
* The rulebook's other grounds of refusal (čl. 7 tač. a, b, d, e) are absent; they are left out of the situation type, for both norms alike.
-/

namespace BihLaw.Findings.Bih1896

open BihLaw

/-- An application for the travel document for refugees. -/
structure Application where
  /-- refugee status recognised by a final decision, and no decision ending or revoking it is in effect -/
  refugee : Bool
  /-- the documents are enclosed and the data given (ZPI čl. 21 st. 1 t. 1, rulebook čl. 6) -/
  complete : Bool
  /-- a valid travel document for refugees exists in the applicant's name, also one held by an authority -/
  hasValidOne : Bool
  /-- a ground of ZPI čl. 21 st. 1 t. 2 or 3 or st. 2 has been found -/
  refusalGround : Bool
  /-- a protective measure of ZPI čl. 25a st. 2 is running -/
  protectiveBan : Bool
  /-- proceedings to end or revoke the status have been started and not decided (BIH-1896) -/
  statusProceedings : Bool
  /-- an earlier document of the applicant was seized (BIH-1897) -/
  seized : Bool
  /-- the reason for that seizure still exists (BIH-1897) -/
  reasonPersists : Bool
  deriving DecidableEq, Repr

inductive Decision where
  | issue
  | refuse
  deriving DecidableEq, Repr

/-- How čl. 75 stands to čl. 78 st. 2. -/
inductive Reading where
  /-- the refugee has a right to the document (čl. 78 st. 2); the reading taken -/
  | right
  /-- the Ministry has a discretion to issue it ('može izdati', čl. 75) -/
  | discretion
  deriving DecidableEq, Repr

def asylum (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o azilu", gazette := "Službeni glasnik BiH 11/16, 16/16", article }

def zpi (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnoj ispravi za izbjeglice", gazette := "Službeni glasnik BiH 65/16", article }

/-- ZPI čl. 21 st. 1 t. 2, 3 and st. 2, taken as exceptions of the right, against the finding. -/
def grounds : Exception Application := { source := zpi "čl. 21 st. 1 t. 2, 3, st. 2", holds := fun a => a.refusalGround = true }

/-- ZPI čl. 25a st. 2. -/
def protectiveMeasure : Exception Application := { source := zpi "čl. 25a st. 2", holds := fun a => a.protectiveBan = true }

/-- Asylum law čl. 78 st. 2 with čl. 75 (quoted above). Conditions: a recognised refugee; a complete application; no valid document of the kind. Allowed on either reading:
the document is issued. -/
def lawful (r : Reading) : Norm Application Decision :=
  { source := match r with
      | .right => asylum "čl. 78 st. 2"
      | .discretion => asylum "čl. 75"
    enacted := 20160227
    scope := fun a => a.refugee = true ∧ a.complete = true ∧ a.hasValidOne = false
    exceptions := [grounds, protectiveMeasure]
    deontic := .permission fun _ d => d = .issue }

/-- Rulebook čl. 7 tač. c (quoted above). Condition: proceedings to end or revoke the applicant's status have been started. Compliant: the application is refused. -/
def refuseOnceStarted : Norm Application Decision :=
  { source := rulebook "čl. 7 tač. c"
    enacted := 20160910
    scope := fun a => a.statusProceedings = true
    deontic := .duty fun _ d => d = .refuse }

/-- A state law of this file and the rulebook, neither giving way by a clause, are never settled. -/
theorem unsettled (r : Reading) (n : Norm Application Decision) (hn : n.source.rank = .bylaw) (hy : ∀ src, ¬ n.yields src) :
    ¬ Settled (lawful r) n ∧ ¬ Settled n (lawful r) :=
  unsettled_of_rank_ne (by rw [hn]; cases r <;> simp [lawful, asylum]) (fun h => h) (hy _)

def witness : Application :=
  { refugee := true, complete := true, hasValidOne := false, refusalGround := false, protectiveBan := false, statusProceedings := true,
    seized := false, reasonPersists := false }

/-- The witness in words: the Ministry has started, of its own motion, proceedings to end a refugee's status because the circumstances in the country of origin have changed
(čl. 52 st. 1 tač. f), and has not decided. The refugee files a complete application for a travel document and has no valid one. They are still a refugee, so the law
gives them the document; the rulebook orders a refusal. -/
theorem conflict (r : Reading) : GenuineConflict (lawful r) refuseOnceStarted :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl⟩, by simp [lawful, grounds, protectiveMeasure, witness]⟩, Norm.applies_of_no_exceptions rfl rfl, .issue, rfl, Decision.noConfusion⟩,
    unsettled r _ rfl (fun _ h => h)⟩

/-- Control: once a decision ending the status has effect there is no right, and nothing collides. -/
theorem apart_once_status_ended (r : Reading) (a : Application) (h : a.refugee = false) : ¬ Collide (lawful r) refuseOnceStarted a :=
  fun ⟨hr, _, _⟩ => Bool.noConfusion (h.symm.trans hr.1.1)

end BihLaw.Findings.Bih1896
