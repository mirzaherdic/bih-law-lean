import BihLaw.Defeasible

/-!
# BIH-2406, cross-check (MH-2208)

Second formalization, written from the articles before the first one was opened.

* Zakon o fitofarmaceutskim sredstvima Bosne i Hercegovine, čl. 61 st. 1 and 2: fixed fines of 3.000 KM (legal person) and
  2.000 KM (individual acting in a self-employed activity), 'koja se naplaćuje odmah na licu mjesta'.
* Zakon o prekršajima (state): the authorised body acts by a misdemeanour order or by a request to the court (čl. 26 st. 1);
  the order gives eight days to pay or to ask for a court decision (čl. 28 st. 1 tač. l), payment of half within them
  discharges the other half (čl. 30 st. 2), and a request for a court decision voids the sanction (čl. 32 st. 2).

The question is whether the inspector may take the whole fine on the spot from a person who has not chosen to pay it.
Amounts are in KM.
-/

namespace BihLaw.Findings.Bih2406CrossCheck

/-- The act that lays the misdemeanour down. -/
inductive Law where
  | plantProtection
  | otherStateLaw
  | otherLegalOrder
  deriving DecidableEq

/-- Who deals with the misdemeanour. Čl. 54 st. 1 gives supervision to the agricultural, phytosanitary and sanitary inspectors. -/
inductive Body where
  | agriculturalInspector
  | phytosanitaryInspector
  | sanitaryInspector
  | otherAuthorised
  | notAuthorised
  deriving DecidableEq

/-- Who committed the misdemeanour. The responsible person is fined 'na licu mjesta' too, without 'odmah' (čl. 61 st. 3), and other individuals under čl. 63. -/
inductive Offender where
  | legalPerson
  | soleTrader
  | responsiblePerson
  | naturalPerson
  deriving DecidableEq

/-- A misdemeanour found by a body, at the moment the body deals with it on the spot. -/
structure Case where
  law : Law
  /-- The act is one of those the article on on-the-spot fines lists. -/
  listed : Bool
  body : Body
  offender : Offender
  /-- The offender is a minor; an order cannot be issued against one (Zakon o prekršajima čl. 27 st. 5). -/
  minor : Bool
  /-- The offender freely pays the whole fine at once. -/
  paysFreely : Bool
  /-- The offender has a residence or seat in BiH (Zakon o prekršajima čl. 33 has a rule for those who have none). -/
  resident : Bool

/-- What the body takes on the spot, in KM. -/
structure Conduct where
  taken : Nat

/-- Zakon o prekršajima čl. 3 st. 1 tač. a: police, 'inspektor ili lice ovlašteno za obavljanje inspekcije', or another body
with public powers. The inspectors of the special law are inspectors in this sense. -/
def Body.authorised : Body → Prop
  | .notAuthorised => False
  | _ => True

/-- Čl. 61 does not name who collects the fine. Supervision belongs to 'poljoprivredni, fitosanitarni i sanitarni inspektori,
svaki u okviru svojih nadležnosti' (čl. 54 st. 1), and only they are on the spot under this law: an inference. -/
def competent : Body → Prop
  | .agriculturalInspector => True
  | .phytosanitaryInspector => True
  | .sanitaryInspector => True
  | _ => False

/-- Čl. 61 st. 1 to 3, čl. 63. -/
def spotFine : Offender → Nat
  | .legalPerson => 3000
  | .soleTrader => 2000
  | .responsiblePerson => 1000
  | .naturalPerson => 1000

/-- The offenders the cited paragraphs fine. -/
def reached : Offender → Prop
  | .legalPerson => True
  | .soleTrader => True
  | _ => False

def specialSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o fitofarmaceutskim sredstvima Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 49/04", article := "čl. 61 st. 1, 2" }

def misdemeanourSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := article }

/-- Čl. 61 st. 1: 'Mandatnom kaznom od 3.000 KM, koja se naplaćuje odmah na licu mjesta, kažnjava se za prekršaj pravna osoba:
…' (items a to o). St. 2: 'Novčanom kaznom od 2.000 KM, koja se naplaćuje odmah na licu mjesta, kažnjava se za prekršaj iz
prethodnog stava pojedinac, koji učini radnju u vezi sa samostalnim obavljanjem djelatnosti.' Whoever is to collect the fine
at once may take the whole of it. -/
def collectAtOnce : Norm Case Conduct :=
  { source := specialSource
    enacted := 20041110
    scope := fun s => s.law = .plantProtection ∧ s.listed = true ∧ competent s.body ∧ reached s.offender
    deontic := .permission fun s c => c.taken = spotFine s.offender }

/-- Čl. 33: a person without residence in BiH may be offered payment at the police station or the body's office, and one
who does not pay may be taken to the court at once. It orders no payment, but it changes the eight days, so such a person is
left out. -/
def nonResident : Exception Case :=
  { source := misdemeanourSource "čl. 33", holds := fun s => s.resident = false }

/-- Čl. 1: the law governs how authorised bodies proceed 'kada odlučuju o prekršajima propisanim zakonima i drugim propisima
institucija Bosne i Hercegovine'. Čl. 28 st. 1 tač. l: 'novčana kazna, šteta i troškovi trebaju platiti ili da okrivljeni mora
zatražiti sudsko odlučivanje o prekršajnom nalogu u roku od osam dana od dana uručenja'. Čl. 30 st. 2: 'Ako lice prihvati
odgovornost za prekršaj i u roku od osam dana od dana prijema prekršajnog naloga plati polovinu od punog iznosa izrečene
novčane kazne utvrđene prekršajnim nalogom, oslobađa se plaćanja druge polovine'. Čl. 32 st. 2: 'Ako okrivljeni zahtijeva
sudsko odlučivanje, sankcije određene u prekršajnom nalogu smatrat će se ništavnim.' The order becomes enforceable only
when neither is done (čl. 31 st. 1). So the body may take nothing on the spot from a person who does not pay freely. This
holds for every misdemeanour of state law: where no order can be issued, against a minor too, the body can only go to
the court (čl. 26, 34). -/
def eightDays : Norm Case Conduct :=
  { source := misdemeanourSource "čl. 30 st. 2; čl. 32 st. 2"
    enacted := 20070612
    scope := fun s => s.law ≠ .otherLegalOrder ∧ s.body.authorised
    exceptions := [nonResident]
    deontic := .duty fun s c => s.paysFreely = true ∨ c.taken = 0 }

/-- A legal person with its seat in BiH that does not pay freely. -/
def witness : Case :=
  { law := .plantProtection, listed := true, body := .agriculturalInspector, offender := .legalPerson, minor := false
    paysFreely := false, resident := true }

/-- Every case of the on-the-spot fine is a misdemeanour of state law dealt with by an authorised body, and not the reverse. -/
theorem special_narrower : MoreSpecific collectAtOnce eightDays := by
  constructor
  · intro t ⟨hl, _, hb, _⟩
    refine ⟨by simp [hl], ?_⟩
    cases h : t.body <;> simp_all [competent, Body.authorised]
  · exact ⟨{ witness with law := .otherStateLaw }, ⟨by simp, trivial⟩, by simp [collectAtOnce]⟩

/-- The special law is the earlier one, the misdemeanour law the later and general one: the two rules point opposite ways.
Neither law has a clause on the other. -/
theorem unsettled : ¬ Settled collectAtOnce eightDays ∧ ¬ Settled eightDays collectAtOnce :=
  unsettled_specialis_posterior ⟨rfl, rfl, special_narrower⟩
    ⟨rfl, rfl, by simp [eightDays, collectAtOnce, misdemeanourSource, specialSource], by decide, by decide⟩

theorem eightDays_applies {s : Case} (h : eightDays.scope s) (hr : s.resident = true) : eightDays.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp [eightDays] at he
  subst he
  simp [nonResident, hr]

/-- A legal person does not keep the records on plant protection products in the prescribed way (čl. 61 st. 1 tač. e) and does not
accept the fine. The special law lets the agricultural inspector take 3.000 KM on the spot; under the misdemeanour law the
person has eight days to pay half or to ask for the court, and nothing may be taken before. -/
theorem conflict : GenuineConflict collectAtOnce eightDays := by
  refine ⟨witness, ⟨?_, eightDays_applies ⟨by decide, trivial⟩ rfl, ⟨spotFine witness.offender⟩, rfl, ?_⟩, unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, trivial, trivial⟩
  · simp [eightDays, witness, spotFine]

/-! ## Controls -/

/-- Nothing collides where the offender freely pays the whole fine at once. -/
theorem no_collision_if_paid_freely {s : Case} (h : s.paysFreely = true) : ¬ Collide collectAtOnce eightDays s := by
  intro ⟨_, _, c, _, hn⟩
  exact hn (Or.inl h)

/-- The reading not taken: the special law only fixes the amount and lets the inspector accept it on the spot, and how the fine
is imposed is left to the misdemeanour law. The words say the fine 'se naplaćuje odmah', not that it can be paid at once. -/
def acceptAtOnce : Norm Case Conduct :=
  { collectAtOnce with
    deontic := .permission fun s c => s.paysFreely = true ∧ c.taken = spotFine s.offender }

theorem no_conflict_if_only_accepted : ¬ GenuineConflict acceptAtOnce eightDays := by
  intro ⟨_, ⟨_, _, c, hp, hn⟩, _⟩
  exact hn (Or.inl hp.1)

end BihLaw.Findings.Bih2406CrossCheck
