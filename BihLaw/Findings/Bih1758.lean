import BihLaw.Defeasible

/-!
# BIH-1758: the minister may release a police officer from secrecy (ZHK Zakon o policijskim službenicima čl. 37 st. 3), and the officer must keep marked data secret until the marking is removed (state Zakon o zaštiti tajnih podataka čl. 11 st. 1)

* Zakon o policijskim službenicima Županije Zapadnohercegovačke (Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25) čl. 37 st. 3: 'Ministar može iz valjanog razloga ili po zahtjevu ovlaštenog tijela osloboditi sadašnjeg ili bivšeg policijskog službenika obveze čuvanja povjerljivih podataka.'
  St. 1: 'Policijski službenik čuvat će sve povjerljive podatke i materijale do kojih dođe,osim kada obavljanje dužnosti ili zakonske odredbe zahtijevaju drugačije.'
  St. 2: 'Na prijedlog policijskog komesara, ministar donosi propis o rukovanju podacima koji su određeni kao povjerljivi a koje koristi policijsko tijelo. Tim se propisom određuju procedure za određivanje povjerljivosti, stupnja povjerljivosti i pristup povjerljivim podacima.'
* State Zakon o zaštiti tajnih podataka (Službeni glasnik BiH 54/05, 12/09) čl. 11 st. 1: 'Svi zvaničnici iz člana 5., odnosno člana 6.
  Zakona, kao i ostali zvaničnici i zaposlenici, koji imaju zakonsko ovlaštenje za pristup tajnim podacima, imaju obavezu čuvati tajnim
  podatke sve do skidanja oznake tajnosti s njih bez obzira na to kako su do njih došli, a to važi i nakon … prestanka radnog odnosa …'

Formalized in MH-1275. The same question in six laws, read alike: BIH-1753 to BIH-1758.

**Both govern.** The state law binds 'organi uprave na svim drugim nivoima vlasti' and 'zaposlenici u tim organima' (čl. 2), so also a cantonal
police officer. Čl. 24 st. 2 has every document treated as secret 'ako je označen stepenom tajnosti'. The cantonal article says 'povjerljivi podaci', not 'tajni'. Its st. 1 covers 'sve povjerljive podatke … do kojih [službenik] dođe',
whoever they come from, and st. 2 speaks of data 'određeni kao povjerljivi' with a 'stupanj povjerljivosti', the way one speaks of marked
data; čl. 107 of the same law punishes 'otkrivanje tajnih podataka' without another duty of secrecy in the law. The model takes the narrow view all the same: of the marked data it
counts as confidential by the marking alone only those of the state law's degree POVJERLJIVO, the word of the article itself.

**What the release does.** It frees the officer from the duty to keep the data secret, so it allows telling them to someone with no right of
access. It is not limited to the duty of st. 1: st. 4 names 'st. 1' where it means that duty, the release does not. The other
reading, that only the cantonal duty ends and the state duty stays, would leave the release without effect for marked data; the text says
nothing of the kind. The laws of Kanton Sarajevo (čl. 43 st. 3), Posavski kanton (čl. 49 st. 3) and
Kanton 10 (čl. 47 st. 3) allow the release only 'u skladu sa Zakonom o zaštiti tajnih podataka', that of Bosansko-podrinjski kanton (čl. 45
st. 3) 'u skladu sa zakonom'; this law has no such words. With them nothing would collide (`apart_with_clause`).

**What the state law knows.** Secrecy ends by the date, event or time set, or when the authorised person lifts it (čl. 25 st. 1, 22). No
provision releases one person while the marking stands. A minister who is the authorised person for the data can lift the marking; then the
two laws agree (`apart_when_unmarked`). The witness has data another body marked. Passing data to a person entitled to them breaks neither
law (`authorised_is_lawful`).

**Priority.** Two legal orders. The state law's čl. 87 st. 2 prefers it to 'trenutno važeći propisi', the regulations in force in 2005; the
cantonal law is later. No clause of the cantonal law gives way.

**Open term.** 'Iz valjanog razloga' is for the minister to judge. The other ground, a request of an authorised body, needs no such
judgment (`conflict_on_request`).
-/

namespace BihLaw.Findings.Bih1758

open BihLaw

/-- The degrees of secrecy (state law čl. 19). -/
inductive Degree where
  | interno
  | povjerljivo
  | tajno
  | vrloTajno
  deriving Repr, DecidableEq

/-- A present or former police officer of the canton and a datum the officer came across in the service. -/
structure Case where
  /-- legal authority for access to classified data (state law čl. 11 st. 1) -/
  lawfulAccess : Bool
  /-- the marking of secrecy that stands on the datum; `none` when it never had one or it was removed -/
  marking : Option Degree
  /-- confidential for the police without regard to a marking (cantonal law st. 1) -/
  policeConfidential : Bool
  /-- the secrecy was set to hide an offence, an abuse or an error (state law čl. 9) -/
  setToConceal : Bool
  /-- the duty or a law requires otherwise than secrecy (cantonal law st. 1) -/
  otherwiseRequired : Bool
  /-- the minister has released the officer -/
  released : Bool
  /-- an authorised body asked for the release -/
  requestedByBody : Bool
  deriving Repr

/-- What the officer does with the datum. -/
inductive Conduct where
  | keepsSecret
  /-- tells it to a person entitled to access -/
  | tellsAuthorised
  /-- tells it to a person not entitled to access -/
  | tellsUnauthorised
  deriving Repr, DecidableEq

def releaseSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o policijskim službenicima Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25",
    article := "čl. 37 st. 3" }

/-- 'iz valjanog razloga'. -/
def goodReason : OpenTerm Case :=
  { term := "iz valjanog razloga"
    source := releaseSource
    decidedBy := "the cantonal minister of internal affairs"
    why := "the law gives no criteria for a good reason" }

/-- The data the officer's cantonal duty covers (st. 1 and 2, quoted above): confidential data, and
among the marked ones those of the degree POVJERLJIVO. Other degrees are left to `policeConfidential`. -/
def Covered (s : Case) : Prop :=
  s.policeConfidential = true ∨ s.marking = some .povjerljivo

/-- čl. 37 st. 3 (quoted above). Conditions encoded: the minister has released the present or former officer, for a good reason (open term) or at the
request of an authorised body, from a duty of secrecy the officer has under st. 1 (data it covers, and nothing requires otherwise).
Allowed: any conduct, since the officer no longer has to keep the datum secret. -/
def release : Norm Case Conduct :=
  { source := releaseSource
    scope := fun s => s.released = true ∧ (goodReason.Holds s ∨ s.requestedByBody = true) ∧ Covered s ∧ s.otherwiseRequired = false
    deontic := .permission fun _ _ => True }

/-- State law čl. 9: 'Ne može imati karakter tajnosti onaj podatak kojem se tajnost određuje s namjerom prikrivanja izvršenog krivičnog
djela, prekoračenja ili zloupotrebe ovlaštenja …'. -/
def concealment : Exception Case :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti tajnih podataka",
                gazette := "Službeni glasnik BiH 54/05, 12/09", article := "čl. 9" }
    holds := fun s => s.setToConceal = true }

/-- Kept secret in the sense of the state law: not disclosed to an unauthorised person (čl. 4 st. 1 tač. h). -/
def KeptSecret (c : Conduct) : Prop := c ≠ .tellsUnauthorised

/-- State law čl. 11 st. 1 (quoted above). Conditions encoded: an employee (every officer is or was one, čl. 2) with legal authority for
access, and a marking that still stands. The duty outlasts the employment, so nothing turns on whether the officer still serves. Exception:
čl. 9. Compliant: the datum is kept secret. -/
def keepSecret : Norm Case Conduct :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti tajnih podataka",
                gazette := "Službeni glasnik BiH 54/05, 12/09", article := "čl. 11 st. 1" }
    scope := fun s => s.lawfulAccess = true ∧ s.marking ≠ none
    exceptions := [concealment]
    deontic := .duty fun _ c => KeptSecret c }

/-- A datum a state agency marked POVJERLJIVO and shared with the canton's police; the marking stands; the minister releases an officer with
access to it of his own motion. -/
def witness : Case := ⟨true, some .povjerljivo, true, false, false, true, false⟩

/-- The same, with the release given at the request of an authorised body. -/
def witnessOnRequest : Case := { witness with requestedByBody := true }

theorem keepSecret_applies (s : Case) (ha : s.lawfulAccess = true) (hm : s.marking ≠ none) (hc : s.setToConceal = false) :
    keepSecret.applies s := by
  refine ⟨⟨ha, hm⟩, fun e he hh => ?_⟩
  cases he with
  | head => exact Bool.noConfusion (hc.symm.trans hh)
  | tail _ h => cases h

theorem unsettled : ¬ Settled release keepSecret ∧ ¬ Settled keepSecret release :=
  unsettled_of_order_ne (by simp [release, releaseSource, keepSecret]) (fun h => h) (fun h => h)

/-- The witness in words: the minister, for a reason he finds good, releases the officer from secrecy about a datum a state agency marked. The
cantonal law then lets the officer tell it to anyone; the state law still forbids telling it to a person without access, because the
marking stands. It rests on the minister's finding of a good reason. -/
theorem conflict (h : Determined [goodReason] witness) : GenuineConflict release keepSecret :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (h _ (List.Mem.head _)), Or.inl rfl, rfl⟩,
    keepSecret_applies _ rfl (fun h => nomatch h) rfl, .tellsUnauthorised, trivial, fun h => h rfl⟩, unsettled⟩

/-- On the other ground of the same sentence no open term is needed. -/
theorem conflict_on_request : GenuineConflict release keepSecret :=
  ⟨witnessOnRequest, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl, Or.inl rfl, rfl⟩,
    keepSecret_applies _ rfl (fun h => nomatch h) rfl, .tellsUnauthorised, trivial, fun h => h rfl⟩, unsettled⟩

/-- Control: once the marking is removed nothing collides. -/
theorem apart_when_unmarked (s : Case) (h : s.marking = none) : ¬ Collide release keepSecret s :=
  fun ⟨_, hk, _⟩ => hk.1.2 h

/-- Control: telling a person entitled to access honours the state law too, so the clash is only about others. -/
theorem authorised_is_lawful : KeptSecret .tellsAuthorised := fun h => Conduct.noConfusion h

/-- The release as the laws of Kanton Sarajevo, Posavski kanton and Kanton 10 write it, 'u skladu sa Zakonom o zaštiti tajnih podataka': only for data whose
marking has been removed. -/
def releaseWithClause : Norm Case Conduct :=
  { release with scope := fun s => release.scope s ∧ s.marking = none }

/-- Control: with that clause the two laws would agree. -/
theorem apart_with_clause (s : Case) : ¬ Collide releaseWithClause keepSecret s :=
  fun ⟨hr, hk, _⟩ => hk.1.2 hr.1.2

end BihLaw.Findings.Bih1758
