import BihLaw.Defeasible

/-!
# BIH-2139: returning a benefit paid without a right and without any fault, Kanton Sarajevo

* "14/09": the FBiH law amending the law on the basics of social protection (Službene novine Federacije BiH 14/09), its own čl. 25: 'Lice kojem je isplaćeno
  novčano primanje prema ovom Zakonu a na koje nije imalo pravo, dužno je vratiti primljeni iznos ako je: 1. na osnovu netačnih podataka za koje je znalo ili
  moralo znati da su netačni, ili je na drugi protivpravni način ostvarilo novčano primanje koje mu, prema ovom Zakonu, ne pripada ili je ostvarilo novčano
  primanje u većem iznosu nego što mu pripada; 2. ostvarilo novčano primanje zato što nije prijavilo nastale promjene koje utiču na gubitak, prestanak ili
  smanjenje obima nekog prava, a znalo je ili moralo znati za te promjene; 3. primilo novčani iznos veći od iznosa koji mu je određen rješenjem.'
* "KZ": the Kanton Sarajevo social protection law (Službene novine Kantona Sarajevo 38/14 to 13/25) čl. 13a st. 3: 'Osobe iz stava 1. ovog člana, odnosno
  osoba koja je preuzimala isplatu novčanih primanja u ime korisnika, a na koje korisnik nije imao pravo, dužne su vratiti primljeni iznos, o čemu prvostepeni
  organ odlučuje rješenjem …'. The persons of st. 1: 'Korisnik prava iz socijalne zaštite i zaštite porodice sa djecom, odnosno staratelj ili punomoćnik'.

**The reading of čl. 25 (closed list).** The article does not say 'samo', and gives no express permission. It is read as also saying when nothing is owed back:

* it starts from every benefit paid without a right and then asks for one of three cases ('ako je'). If all such benefits had to be returned, the three cases
  would say nothing, and the words 'za koje je znalo ili moralo znati' and 'a znalo je ili moralo znati' would protect nobody;
* where the federal law wants the return of whatever was paid without a right, it says so without cases (Zakon o zaštiti civilnih žrtava rata 60/23 čl. 48 st. 1).

**The canton cannot add a case.** The reading of čl. 19 st. 2 of the law of 1999 is that of BIH-2125, 2126, 2127 and 2132 (MH-1570): the canton sets amounts,
conditions, procedure and use 'ukoliko to nije uređeno ovim zakonom', so where a federal article itself says under which conditions something holds, the canton
cannot add to them to the person's burden. When a benefit is returned is regulated by čl. 25, which is part of the law amending that law and speaks of its rights.

If čl. 25 only imposed a duty in its three cases and left the others open, nothing would collide (`no_collision_if_not_closed`).

**Priority.** Two legal orders and no clause by which čl. 25 yields to a cantonal rule. KZ čl. 2 applies the federal law to what KZ does not regulate; it does not
make KZ čl. 13a yield. The federal law is the higher one, which names the norm to apply and does not settle the pair.
-/

namespace BihLaw.Findings.Bih2139

open BihLaw

/-- Who received the money (KZ čl. 13a st. 1 and 3). -/
inductive Recipient where
  | beneficiary
  | guardianOrProxy
  | collector
  deriving DecidableEq, Repr

/-- A monthly benefit paid in Kanton Sarajevo. Amounts in fening. -/
structure Payment where
  recipient : Recipient
  /-- A benefit of social protection or protection of families with children (KZ čl. 13a st. 1). -/
  socialProtection : Bool
  /-- 'novčano primanje prema ovom Zakonu': a right of the amended law of 1999, not one only the canton gives (its čl. 19 st. 3). -/
  underFederalLaw : Bool
  /-- What was paid. -/
  received : Nat
  /-- What the law gives the beneficiary for that month; 0 where there is no right. -/
  belongs : Nat
  /-- What the decision under which it was paid set. -/
  setByDecision : Nat
  /-- Obtained on wrong data the person knew or had to know were wrong (čl. 25 item 1). -/
  knowinglyWrongData : Bool
  /-- Obtained in another unlawful way (čl. 25 item 1). -/
  otherUnlawfulWay : Bool
  /-- Obtained because a change the person knew or had to know of was not reported (čl. 25 item 2). -/
  knownChangeNotReported : Bool
  deriving Repr

inductive Act where
  | giveBack
  | keep
  deriving DecidableEq, Repr

/-- Paid without a right, wholly or in part. -/
def Undue (s : Payment) : Prop := s.belongs < s.received

/-- The three cases of čl. 25. The last words of item 1 ('ili je ostvarilo novčano primanje u većem iznosu nego što mu pripada') may be tied to the wrong data
and unlawful ways before them or stand alone. They are written here as standing alone, the reading that makes more persons return; they concern a person to whom
some amount belongs, since the words before them speak of a benefit that does not belong at all. -/
def ReturnCase (s : Payment) : Prop :=
  s.knowinglyWrongData = true ∨ s.otherUnlawfulWay = true ∨ (0 < s.belongs ∧ s.belongs < s.received) ∨
    s.knownChangeNotReported = true ∨ s.setByDecision < s.received

def federal : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o izmjenama i dopunama Zakona o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 14/09", article := "čl. 25" }

def cantonal : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article := "čl. 13a st. 3" }

/-- 14/09 čl. 25 (quoted above), what it says of the other cases on the closed reading: the money may be kept. Conditions encoded: the person who was paid the
benefit is the beneficiary, the benefit is one of the federal law, it was paid without a right, and none of the three cases holds. -/
def mayKeep : Norm Payment Act :=
  { source := federal
    scope := fun s => s.recipient = .beneficiary ∧ s.underFederalLaw = true ∧ Undue s ∧ ¬ ReturnCase s
    deontic := .permission fun _ a => a = .keep }

/-- 14/09 čl. 25, the duty it states in words: return in the three cases. -/
def returnInCases : Norm Payment Act :=
  { source := federal
    scope := fun s => s.recipient = .beneficiary ∧ s.underFederalLaw = true ∧ Undue s ∧ ReturnCase s
    deontic := .duty fun _ a => a = .giveBack }

/-- KZ čl. 13a st. 3 (quoted above). Conditions encoded: a benefit of social protection or protection of families with children to which the beneficiary had no
right. Every kind of recipient is bound, and fault plays no part. Compliant: the amount is given back. -/
def returnAlways : Norm Payment Act :=
  { source := cantonal
    scope := fun s => s.socialProtection = true ∧ Undue s
    deontic := .duty fun _ a => a = .giveBack }

/-- The two norms collide in exactly the cases čl. 25 leaves out, for a federal benefit paid to the beneficiary. -/
theorem collide_iff (s : Payment) :
    Collide mayKeep returnAlways s ↔
      s.recipient = .beneficiary ∧ s.underFederalLaw = true ∧ s.socialProtection = true ∧ Undue s ∧ ¬ ReturnCase s := by
  constructor
  · intro ⟨ha, hb, _⟩
    exact ⟨ha.1.1, ha.1.2.1, hb.1.1, ha.1.2.2.1, ha.1.2.2.2⟩
  · intro ⟨h1, h2, h3, h4, h5⟩
    exact ⟨Norm.applies_of_no_exceptions rfl ⟨h1, h2, h4, h5⟩, Norm.applies_of_no_exceptions rfl ⟨h3, h4⟩,
      .keep, rfl, fun h => Act.noConfusion h⟩

/-- Witness: the centre grants a permanent allowance of 300 KM a month although a son is able to maintain the person. The person had stated the son and his
income correctly and nothing changed later; the centre misjudged the facts. The person was paid what the decision set, and had no right to any of it. -/
def witness : Payment :=
  { recipient := .beneficiary, socialProtection := true, underFederalLaw := true, received := 30000, belongs := 0, setByDecision := 30000,
    knowinglyWrongData := false, otherUnlawfulWay := false, knownChangeNotReported := false }

/-- None of the three federal cases holds, so on the closed reading the person may keep the money; the canton orders it returned. -/
theorem conflict : GenuineConflict mayKeep returnAlways :=
  ⟨witness, (collide_iff witness).2 ⟨rfl, rfl, rfl, by simp [Undue, witness], by simp [ReturnCase, witness]⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control, the reading not taken: if čl. 25 only imposed a duty in its three cases, nobody would be told two things. -/
theorem no_collision_if_not_closed (s : Payment) : ¬ Collide returnInCases returnAlways s :=
  fun ⟨_, _, h⟩ => h .giveBack ⟨rfl, rfl⟩

/-- Control: for a right only the canton gives nothing collides. -/
theorem no_collision_for_cantonal_right (s : Payment) (h : s.underFederalLaw = false) : ¬ Collide mayKeep returnAlways s :=
  fun hc => by have := ((collide_iff s).1 hc).2.1; rw [h] at this; exact Bool.noConfusion this

/-- Control: who was paid more than the decision set returns it under both laws. -/
theorem no_collision_above_decision (s : Payment) (h : s.setByDecision < s.received) : ¬ Collide mayKeep returnAlways s :=
  fun hc => ((collide_iff s).1 hc).2.2.2.2 (.inr (.inr (.inr (.inr h))))

end BihLaw.Findings.Bih2139
