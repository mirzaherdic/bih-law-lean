import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0047, cross-check (MH-281)

Second formalization, written without reading `BihLaw.Findings.Bih0047` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/state/`.

**The law.** Zakon o radu u institucijama Bosne i Hercegovine (Službeni glasnik BiH 26/04, 7/05,
48/05, 60/10, 32/13, 93/17, 59/22, 88/23; the Parliamentary Assembly's unofficial consolidated
text), čl. 71 st. 1 tač. a, third indent: "Radni odnos prestaje: a) po sili zakona: … • ako mu je po
zakonu, odnosno pravosnažnoj odluci suda ili drugog nadležnog organa, zabranjeno da obavlja određene
poslove, a ne može se rasporediti na druge poslove - danom dostavljanja pravosnažne odluke o zabrani
obavljanja tih poslova;"

Read with čl. 87 st. 1 ("Zaposlenik može biti stavljen na raspolaganje u slučaju ukidanja
poslodavca ili u slučaju kada se Pravilnikom poslodavca, iz bilo kojih razloga, ukine radno mjesto,
i u drugim slučajevima određenim zakonom.") and čl. 88 st. 3 ("Za vrijeme trajanja raspolaganja,
zaposlenik ima pravo na plaću u visini koju bi ostvario kao da radi kod poslodavca."): an employee
on raspolaganje is still employed and paid; the employment ends only when the period runs out
(čl. 88 st. 4). Scope: čl. 1 st. 2, čl. 2 (as in the pravilnik's čl. 2).

**The pravilnik.** Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama
Bosne i Hercegovine (Službeni glasnik BiH 19/12; Council of Ministers, under the law's čl. 9 st. 2),
čl. 12:

* st. 1: "Zaposlenik se stavlja na raspolaganje u slučaju ako se ukida poslodavac, ako se pravilnikom
  poslodavca ukine radno mjesto na koje je zaposlenik raspoređen ili ako zaposlenik prestane
  ispunjavati uvjete radnog mjesta na koje je raspoređen, a interni premještaj nije moguć."
* st. 3: "Ukoliko nijedan poslodavac ne prihvati zahtjev za raspoređivanje zaposlenika koji je
  stavljen na raspolaganje, zaposleniku prestaje radni odnos istekom perioda raspolaganja, u roku 15
  dana."

Read with čl. 3 st. 1 (the conditions of a post: "stručne spreme, radnog iskustva i ostalih uvjeta
utvrđenih pravilnikom o unutrašnjoj organizaciji, kao i sposobnostima"), čl. 4 st. 1 tač. c podtač. 3
and čl. 5 st. 3 (an employee who ceased to meet the post's conditions is first transferred to a post
whose conditions he meets), čl. 2 (scope).

**The collision.** A final decision of a court bans an employee of a BiH institution (not a civil
servant) from performing the work of the post he holds, so he no longer meets that post's conditions,
and there is no other post at the employer he can be transferred or assigned to. The decision is
delivered to him. By the law his employment ended by force of law on the day of delivery; by the
pravilnik he is to be put on raspolaganje, which keeps him employed and paid for two to six months
(law čl. 88 st. 1, 3). No treatment honours both (`conflict`). A bylaw against its law, neither
yielding: no reconciling rule decides it; `superior` makes the law prevail.

**Readings.**

* A ban "da obavlja određene poslove" that covers the work of the employee's own post is read as his
  ceasing to meet the conditions of that post (pravilnik čl. 12 st. 1): one cannot meet the conditions
  of a post whose work one may not lawfully do, whether the organisation rulebook names the ban as a
  condition or the ban removes the "sposobnosti" čl. 3 st. 1 requires. The model keeps the two facts
  apart (`bannedFromPostWork`, `ceasedToMeetConditions`); the witness has both. If a ban were not
  "ceasing to meet the conditions", the pravilnik would not apply and nothing collides.
* "a ne može se rasporediti na druge poslove" (law) and "a interni premještaj nije moguć" (pravilnik)
  are both read at the same employer: the law ends the employment "danom dostavljanja", so the
  impossibility must be known on that day, before any search at other employers (which is what
  raspolaganje is for, pravilnik čl. 10 tač. b, čl. 12 st. 2). If "rasporediti" were read to include
  assignment to another employer (as the law's čl. 9 st. 1 tač. b uses the word), the law would end
  the employment only once raspolaganje had failed, and the two could be read together; the end date
  "danom dostavljanja" speaks against that reading. Both are kept as separate fields
  (`reassignableAtEmployer`, `internalTransferPossible`); the witness has neither possible.
* The ban comes from a court; "po zakonu" and bans by another competent body fall under the law too.
* Raspolaganje for a reason other than abolition of the employer or of the post is not one of the law's
  čl. 87 st. 1 cases unless another law provides it; that the pravilnik adds a case is the same defect
  seen from the law's side, not a separate norm here.
-/

namespace BihLaw.Findings.Bih0047CrossCheck

open BihLaw

/-- The employee's group (law čl. 1 st. 2 tač. a–c, pravilnik čl. 2 tač. a–c), as in the BIH-0046
cross-check. -/
inductive Group where
  | institution
  | exempt
  | publicBody
  deriving Repr, DecidableEq

/-- An employee after a decision banning him from certain work.

* `group`, `otherLawProvides`: as in law čl. 1 st. 2 and pravilnik čl. 2 (tač. c "ako zakonom nije
  drugačije određeno").
* `banned`: by law, or by a final decision of a court or another competent body, he is banned from
  performing certain work (law čl. 71 st. 1 tač. a, third indent).
* `banDelivered`: the final decision on the ban has been delivered to him.
* `reassignableAtEmployer`: he can be assigned to other work (at the same employer, see the readings).
* `bannedFromPostWork`: the banned work is the work of the post he holds.
* `ceasedToMeetConditions`: he ceased to meet the conditions of the post he holds (pravilnik čl. 12 st. 1).
* `internalTransferPossible`: an internal transfer is possible (pravilnik čl. 12 st. 1). -/
structure Employee where
  group : Group
  otherLawProvides : Bool
  banned : Bool
  banDelivered : Bool
  reassignableAtEmployer : Bool
  bannedFromPostWork : Bool
  ceasedToMeetConditions : Bool
  internalTransferPossible : Bool
  deriving Repr, DecidableEq

/-- How the employer treats the employee after the ban was delivered. -/
inductive Treatment where
  /-- The employment has ended on the day of delivery. -/
  | ended
  /-- The employee is put on raspolaganje: still employed and paid until the period runs out. -/
  | raspolaganje
  /-- Anything else (kept at work, transferred, dismissed with notice). -/
  | other
  deriving Repr, DecidableEq

def covered (e : Employee) : Prop :=
  e.group = .institution ∨ e.group = .exempt ∨ (e.group = .publicBody ∧ e.otherLawProvides = false)

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o radu u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23",
    article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 19/12",
    article }

/-- Law čl. 71 st. 1 tač. a, third indent. Conditions: an employee the law governs, "po zakonu,
odnosno pravosnažnoj odluci suda ili drugog nadležnog organa, zabranjeno da obavlja određene poslove,
a ne može se rasporediti na druge poslove", the final decision delivered. Duty: the employment has
ended "danom dostavljanja pravosnažne odluke". -/
def endsByLaw : Norm Employee Treatment :=
  { source := lawSrc "čl. 71 st. 1 tač. a",
    scope := fun e => covered e ∧ e.banned = true ∧ e.reassignableAtEmployer = false ∧
      e.banDelivered = true,
    deontic := .duty fun _ c => c = .ended }

/-- Pravilnik čl. 12 st. 1. Conditions: an employee the pravilnik governs who "prestane ispunjavati
uvjete radnog mjesta na koje je raspoređen, a interni premještaj nije moguć" (the other two cases of
the paragraph, abolition of the employer or of the post, are not modelled). Duty: "Zaposlenik se
stavlja na raspolaganje". -/
def raspolaganje : Norm Employee Treatment :=
  { source := pravSrc "čl. 12 st. 1",
    scope := fun e => covered e ∧ e.ceasedToMeetConditions = true ∧ e.internalTransferPossible = false,
    deontic := .duty fun _ c => c = .raspolaganje }

/-- The witness: an employee of a BiH institution, not a civil servant, banned by a final court
decision from the work of his post (so no longer meeting its conditions), with no other post at the
employer; the decision delivered. -/
def witness : Employee :=
  { group := .institution, otherLawProvides := false, banned := true, banDelivered := true,
    reassignableAtEmployer := false, bannedFromPostWork := true, ceasedToMeetConditions := true,
    internalTransferPossible := false }

theorem collide : Collide raspolaganje endsByLaw witness :=
  ⟨⟨⟨Or.inl rfl, rfl, rfl⟩, fun e he => by cases he⟩,
   ⟨⟨Or.inl rfl, rfl, rfl, rfl⟩, fun e he => by cases he⟩,
   fun c ⟨h1, h2⟩ => by
     have h1' : c = Treatment.raspolaganje := h1
     have h2' : c = Treatment.ended := h2
     rw [h1'] at h2'
     cases h2'⟩

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled raspolaganje endsByLaw ∧ ¬ Settled endsByLaw raspolaganje :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails endsByLaw raspolaganje witness :=
  (superior_beats_posterior (a := endsByLaw) (b := raspolaganje) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- An employee banned by a final court decision from the work of his post, with no other post at
the employer: the law ends his employment on delivery of the decision, the pravilnik puts him on
raspolaganje, employed and paid. -/
theorem conflict : GenuineConflict raspolaganje endsByLaw :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0047CrossCheck
