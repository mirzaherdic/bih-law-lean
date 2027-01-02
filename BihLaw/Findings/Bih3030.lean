import BihLaw.Defeasible

/-!
# BIH-3030: permanent access of a legal person with a legal interest to the identity card register: may be granted (state Pravilnik o načinu pristupa evidencijama čl. 7a st. 1, 5 tač. c) vs data used only to carry out the identity card law unless a law provides otherwise (state Zakon o ličnoj karti čl. 25 st. 1)

Formalized in MH-2862.

* Rulebook (Službeni glasnik BiH 35/09, 55/15) čl. 7a st. 1: 'Pravnim licima koja imaju pravni interes na njihov zahtjev se može odobriti stalni pristup podacima.' Čl. 5: 'Stalni pristup podacima mogu
  imati: … c) Ostala pravna lica koja za to imaju pravni interes.' Čl. 1 st. 1: the data are those of all the registers the Agency keeps (Agency law čl. 8 st. 3), the identity card register among them.
* Identity card law (32/01 to 18/12), ZLK, čl. 25 st. 1: 'Organi ovlašteni za vođenje i održavanje centralne, entitetskih i mjesnih evidencija u članu 22. mogu prikupljati, obrađivati, pohranjivati i
  koristiti lične podatke iz evidencije jedino u svrhu provođenja ovog zakona, ako zakonom nije drugačije propisano.' The Agency keeps the central register (čl. 22 st. 1).

**Does the Agency law provide otherwise?** Čl. 8 st. 1 tač. f: the Agency 'izdaje podatke o evidencijama i iz evidencija ovlaštenim institucijama i pravnim licima'.
* Taken: 'ovlaštenim' stands before both nouns and belongs to both, so tač. f reaches a legal person that is authorised, and it names no one who is: the authorisation has to come from a law.
  Čl. 9 st. 2 and 3 open access and transfer to authorities only. Where a law means every legal person with an interest, it says so: residence law čl. 14b ('Sva fizička i pravna lica … da imaju
  legitiman pravni interes').
* Not taken: 'ovlaštenim' belongs to the institutions alone, and every legal person is covered (`no_collision_if_every_legal_person`); or the Agency's own approval is the authorisation
  (`no_collision_if_approval_authorises`), which would let the bylaw fill the exception that čl. 25 leaves to laws.

Both are inferences from the words.

**The law on personal data** (12/25). The person's express consent (čl. 8 st. 1 tač. a) is an exception here, as in BIH-1885. The legitimate interest of a third party (tač. f) is none: the point
'se ne primjenjuje na obradu koju rade javni organi pri obavljanju svojih poslova'.

**Priority.** A bylaw against a law: *lex superior* names the law and does not settle. 'Ako zakonom nije drugačije propisano' yields to laws only.
-/

namespace BihLaw.Findings.Bih3030

open BihLaw

/-- A request of a legal person for permanent access to the identity card register. -/
structure Request where
  /-- it has a legal interest in the data -/
  legalInterest : Bool
  /-- the access serves to carry out the identity card law -/
  carriesOutCardLaw : Bool
  /-- a law authorises this legal person to have the data -/
  authorisedByLaw : Bool
  /-- the persons whose data are seen have expressly consented -/
  consented : Bool
  deriving Repr

structure Conduct where
  /-- the Agency opens the register to the legal person -/
  grantsAccess : Bool
  deriving DecidableEq, Repr

def agencyLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 56/08", article }

/-- Rulebook čl. 7a st. 1 with čl. 5 tač. c (quoted above). Condition: a legal person with a legal interest that asks for it. Allowed: permanent access. -/
def mayGrant : Norm Request Conduct :=
  { source := { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o načinu pristupa evidencijama i razmjeni podataka",
                gazette := "Službeni glasnik BiH 35/09, 55/15", article := "čl. 7a st. 1, čl. 5 tač. c" }
    scope := fun r => r.legalInterest = true
    deontic := .permission fun _ c => c.grantsAccess = true }

/-- What a law provides otherwise: an authorisation in a law (Agency law čl. 8 st. 1 tač. f), and the person's consent (law on personal data čl. 8 st. 1 tač. a). -/
def otherwiseProvided : List (Exception Request) :=
  [{ source := agencyLaw "čl. 8 st. 1 tač. f", holds := fun r => r.authorisedByLaw = true },
   { source := { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article := "čl. 8 st. 1 tač. a" }
     holds := fun r => r.consented = true }]

/-- ZLK čl. 25 st. 1 (quoted above), for the Agency's central register. Compliant: the register is opened only to carry out the ZLK. It yields to other state laws only. -/
def onlyForCards (es : List (Exception Request)) : Norm Request Conduct :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o ličnoj karti državljana Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12", article := "čl. 25 st. 1" }
    scope := fun _ => True
    exceptions := es
    yields := fun s => s.jurisdiction = .state ∧ s.rank = .law ∧ s.act ≠ "Zakon o ličnoj karti državljana Bosne i Hercegovine"
    deontic := .duty fun r c => c.grantsAccess = true → r.carriesOutCardLaw = true }

/-- A company that lets vehicles wants to check the identity cards of its customers. -/
def witness : Request := { legalInterest := true, carriesOutCardLaw := false, authorisedByLaw := false, consented := false }

theorem collide : Collide mayGrant (onlyForCards otherwiseProvided) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨trivial, ?_⟩, ⟨true⟩, rfl, fun h => Bool.noConfusion (h rfl)⟩
  intro e he
  simp only [onlyForCards, otherwiseProvided, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [witness]

/-- The witness in words: a company that lets vehicles asks for permanent access to the identity card register, to check the cards of its customers. It has a legal interest, and no law authorises it. The
rulebook lets the Agency open the register, the identity card law does not. -/
theorem conflict : GenuineConflict mayGrant (onlyForCards otherwiseProvided) :=
  ⟨witness, collide, unsettled_of_rank_ne (by simp [mayGrant, onlyForCards]) (fun h => h)
    (fun h => absurd h.2.1 (by simp [mayGrant]))⟩

/-! ## Controls -/

/-- Where a law authorises the legal person, nothing collides. -/
theorem no_collision_if_authorised (r : Request) (h : r.authorisedByLaw = true) : ¬ Collide mayGrant (onlyForCards otherwiseProvided) r :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) h

/-- Agency law čl. 8 st. 1 tač. f, if it covered every legal person. -/
def everyLegalPerson : Exception Request := { source := agencyLaw "čl. 8 st. 1 tač. f", holds := fun _ => True }

theorem no_collision_if_every_legal_person (r : Request) : ¬ Collide mayGrant (onlyForCards [everyLegalPerson]) r :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) trivial

/-- The same, if the Agency's approval on the ground of the rulebook, the legal interest, made the legal person an 'authorised' one. -/
def approvalAuthorises : Exception Request := { source := agencyLaw "čl. 8 st. 1 tač. f", holds := fun r => r.legalInterest = true }

theorem no_collision_if_approval_authorises (r : Request) : ¬ Collide mayGrant (onlyForCards [approvalAuthorises]) r :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) hc.1.1

end BihLaw.Findings.Bih3030
