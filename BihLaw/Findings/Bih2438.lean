import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-2438: who issues the ruling on the fee for the use of building land in Županija Posavska, before the judgment U-64/17: the municipal service that issues the building permit (Zakon o prostornom uređenju i građenju Županije Posavske čl. 127 st. 7) vs the municipal body for communal affairs or an organisation the council authorised (FBiH Zakon o građevinskom zemljištu, 67/05, čl. 73 st. 4)

Formalized in MH-2277, with its sister pair BIH-2439.

Zakon o prostornom uređenju i građenju Županije Posavske (Narodne novine Županije Posavske 6/16, 10/19, 9/24; 'gradska/' was added by 9/24, in 2016 to 2018
the text read 'općinska služba'):
* čl. 127 st. 7: 'U postupku izdavanja odobrenja za građenje, nadležna gradska/općinska služba kao prethodno pitanje rješava naknadu za uređenje
  građevinskog zemljišta, te naknadu za pogodnost i korištenje građevinskog zemljišta. Odmah po prijemu kompletnog zahtjeva, služba je dužna da utvrdi
  iznose spomenutih naknada i da izda rješenje investitoru u roku od 10 dana o obvezi i uvjetima plaćanja tih naknada. …'
* čl. 124: 'Odobrenje za građenje izdaje nadležna gradska/općinska služba koja je izdala lokacijsku informaciju, odnosno, urbanističku suglasnost …'
* čl. 60 st. 3: 'Program uređenja zemljišta priprema i provodi nadležna gradska/općinska služba i gradska/općinska služba uprave za komunalne poslove …';
  čl. 61 st. 2: 'Nadležna gradska/općinska služba i služba uprave nadležna za komunalne poslove grada/općine …'; also čl. 60 st. 6.
* čl. 61 st. 1: 'Uređenje građevinskog zemljišta financira se iz … naknada za uređenje, korištenje i pogodnost građevinskog zemljišta, u skladu sa Zakonom o
  građevinskom zemljištu ( „Službene novine Federacije BiH“, broj: 67/05) …'

FBiH Zakon o građevinskom zemljištu as in 67/05 (ZGZ; čl. 73 from the excerpt kept for facts before the judgment U-64/17):
* čl. 73 st. 4: 'Rješenje o određivanju naknade za korišćenje gradskog građevinskog zemljišta donosi općinski organ uprave nadležan za komunalne
  poslove, odnosno organizacija koju je općinsko vijeće ovlastilo za obavljanje tih poslova.'
* čl. 73 st. 1: the council's decision introduces the fee; čl. 75 st. 1: its debtors are owners, holders and users of the land.
* čl. 62 st. 3, 72 st. 1: the fee for development is set in the ruling on urban planning consent ('rješenjem o urbanističkoj saglasnosti'); čl. 83
  st. 4: so are, on other building land, the fee for use of item 1 and the one for development, while the fee for built land (item 2) is set 'rješenjem iz
  člana 73. stav 4.'

FBiH Zakon o upravnom postupku (Službene novine Federacije BiH 2/98, 48/99, 61/22):
* čl. 142 st. 1: a body that meets a question 'za čije je rješenje nadležan … neki drugi organ (prethodno pitanje)' may 'sam raspraviti to pitanje, ili
  postupak prekinuti dok nadležni organ to pitanje ne riješi'; st. 2: 'Ako je organ raspravio prethodno pitanje, rješenje takvog pitanja ima pravno
  djelovanje samo u stvari u kojoj je to pitanje riješeno.'

**A ruling, or only a preliminary question?** (`Task`) The cantonal law has the service decide the fee 'kao prethodno pitanje', and its st. 1 applies the
Zakon o upravnom postupku. Taken as that law means the words, the service would settle the fee for the permit only, and the ruling of the body
responsible could still be issued: nothing collides (`no_collision_if_only_preliminary`). It is read as the ruling on the fee (`.ruling`), on these grounds:
* the next sentence orders what čl. 142 and 144 of that law do not know: to set the amounts and 'da izda rješenje investitoru' on the duty and the
  terms of payment, within 10 days; and the investor pays on that ruling;
* waiting for the other body, the second way of čl. 142 st. 1, is not open to a service that is 'dužan' to do so 'odmah';
* the law uses the words more widely than the procedure law: in čl. 142 st. 1 the
  technical inspection, a step of the same procedure, is 'u biti' a 'prethodno pitanje'.
This is an inference, and the main doubt.

**One ruling.** (`Number`) The federal law speaks of one ruling on this fee and says who issues it. Its other articles put other fees into the
planning ruling and this one not, so the choice of the body is deliberate. A second ruling on the same fee by another body is read as contrary to it (`.one`). If rulings of
two bodies could stand side by side, both laws could be kept (`no_collision_if_rulings_add_up`).

**Who is responsible.** Nothing is claimed where the service is itself the municipal body for communal affairs, or where the council has
authorised it for them, granting that it could count as an 'organizacija' (`no_collision_if_responsible`). The cantonal law itself names the two
services side by side (čl. 60 st. 3 and 6, čl. 61 st. 2), so a municipality may have two; whether one of the canton's municipalities had them in those years was not checked.

**The reference to the federal law** (`Reference`) in čl. 61 st. 1 speaks of the financing.
čl. 127 st. 7 names the issuer itself and would say nothing on this fee if the
reference kept the federal rule in place; on that other reading nothing collides (`no_collision_if_reference_keeps_federal_rule`).

**Land.** Only town building land ('gradsko građevinsko zemljište', ZGZ čl. 73) is in the federal scope. Other building land has its own rule (čl. 83 st. 4).

**Time.** Only facts from the publication of 67/05 (30. 11. 2005; its čl. 97 names an earlier day, not used here) to the day before the judgment
was published (94/18, 23. 11. 2018) are in the scope of the federal norm. A law found unconstitutional is not applied 'од дана објављивања
пресуде' (Zakon o postupku pred Ustavnim sudom FBiH, 6/95, 37/03, čl. 40 st. 1), so until then these provisions applied; whether the Court
kept them longer (čl. 40 st. 3, at most six months) is not known and not needed.
The cantonal law is in force since 26. 7. 2016, the eighth day after publication (18. 7. 2016; čl. 205).

**Priority.** Two legal orders; the federal law is the higher one, which names the norm to apply without settling the pair (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih2438

open BihLaw

/-- An investor's request for a building permit, and the fee for the use of the building land. -/
structure Case where
  /-- the day on which the ruling on the fee is due -/
  date : Date
  /-- the municipal service issues the permit (čl. 124), not the Federal Ministry (čl. 65 st. 1) -/
  permitByService : Bool
  /-- the request is complete -/
  complete : Bool
  /-- the land is 'gradsko građevinsko zemljište' -/
  townLand : Bool
  /-- the council has introduced the fee for use and the investor is a debtor of it (ZGZ čl. 73 st. 1, čl. 75 st. 1) -/
  owesFee : Bool
  /-- the service is the municipal administrative body responsible for communal affairs -/
  alsoCommunal : Bool
  /-- the council has authorised the service for those affairs -/
  authorised : Bool
  deriving Repr

/-- What the service does about the fee. -/
inductive Step where
  | nothing
  /-- it settles the question with effect for the permit only -/
  | preliminary
  /-- it issues the ruling on the duty to pay, the amount and the terms -/
  | ruling
  deriving Repr, DecidableEq

/-- Who rules on the fee. -/
structure Handling where
  permitBody : Step
  /-- a ruling of the (other) municipal body responsible for communal affairs -/
  communalBody : Bool
  /-- a ruling of an (other) organisation the council has authorised for those affairs -/
  organisation : Bool
  deriving Repr, DecidableEq

/-- How the cantonal 'kao prethodno pitanje rješava' is read. -/
inductive Task where
  | ruling
  | preliminaryOnly
  deriving Repr, DecidableEq

/-- Whether the federal law leaves room for a second ruling on the same fee. -/
inductive Number where
  | one
  | several
  deriving Repr, DecidableEq

/-- What the cantonal reference to the federal law covers. -/
inductive Reference where
  | financingOnly
  | wholeRegime
  deriving Repr, DecidableEq

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

def fedSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine (67/05)",
    gazette := "Službene novine Federacije BiH 67/05", article }

/-- Whether the service is one of the two the federal law names. -/
def responsible (s : Case) : Prop := s.alsoCommunal = true ∨ s.authorised = true

/-- Čl. 127 st. 7 with čl. 124 (quoted above). Conditions encoded: a permit procedure before the municipal service; a complete request; the investor owes the
fee; the law is in force. Exception: čl. 61 st. 1, by its reading. Compliant: the service issues the ruling on the fee; on the other reading it at least settles
the question for the permit. -/
def permitBodyRules (t : Task) (r : Reference) : Norm Case Handling :=
  { source := cantonSrc "čl. 127 st. 7"
    enacted := 20160726
    scope := fun s => s.permitByService = true ∧ s.complete = true ∧ s.owesFee = true ∧ s.date ≥ ⟨2016, 7, 26⟩
    exceptions := [{ source := cantonSrc "čl. 61 st. 1", holds := fun s => s.townLand = true ∧ r = .wholeRegime }]
    deontic := .duty fun _ x =>
      match t with
      | .ruling => x.permitBody = .ruling
      | .preliminaryOnly => x.permitBody ≠ .nothing }

/-- ZGZ čl. 73 st. 4 with st. 1 and čl. 75 st. 1 (quoted above). Conditions encoded: town building land; the fee is introduced and owed; the time described in
the header. Compliant: one of the two bodies issues the ruling and, where there is one ruling only, nobody else does. -/
def communalBodyRules (n : Number) : Norm Case Handling :=
  { source := fedSrc "čl. 73 st. 4"
    enacted := 20051130
    scope := fun s => s.townLand = true ∧ s.owesFee = true ∧ s.date ≥ ⟨2005, 11, 30⟩ ∧ s.date < ⟨2018, 11, 23⟩
    deontic := .duty fun s x =>
      (x.communalBody = true ∨ x.organisation = true ∨ (x.permitBody = .ruling ∧ responsible s)) ∧
      (n = .one → x.permitBody = .ruling → responsible s) }

/-- May 2017: a municipality with one service for planning and another for communal affairs, which the council has given no further authority. -/
def witness : Case :=
  { date := ⟨2017, 5, 2⟩, permitByService := true, complete := true, townLand := true, owesFee := true, alsoCommunal := false, authorised := false }

theorem canton_applies : (permitBodyRules .ruling .financingOnly).applies witness := by
  refine ⟨⟨rfl, rfl, rfl, by decide⟩, ?_⟩
  intro e he h
  rw [List.mem_singleton.1 he] at h
  exact Reference.noConfusion h.2

/-- On the readings taken, every case both laws govern in which the service is not the body responsible is a collision. -/
theorem collide_of_not_responsible (r : Reference) (s : Case) (hc : (permitBodyRules .ruling r).applies s)
    (hf : (communalBodyRules .one).applies s) (hn : ¬ responsible s) :
    Collide (permitBodyRules .ruling r) (communalBodyRules .one) s :=
  ⟨hc, hf, fun _ ⟨h1, h2⟩ => hn (h2.2 rfl h1)⟩

/-- The witness in words: in May 2017 an investor asks for a permit to build on town building land in a municipality that has one service for planning and
another for communal affairs, and owes the fee for its use. The cantonal law has the planning service, which issues the permit, issue the ruling on the
fee; the federal law has the service for communal affairs, or an authorised organisation, issue it. -/
theorem conflict : GenuineConflict (permitBodyRules .ruling .financingOnly) (communalBodyRules .one) :=
  ⟨witness,
    collide_of_not_responsible _ _ canton_applies (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩)
      (fun h => h.elim Bool.noConfusion Bool.noConfusion),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control, the reading not taken: a preliminary question settled for the permit only leaves the ruling to the body responsible. -/
theorem no_collision_if_only_preliminary (n : Number) (r : Reference) (s : Case) :
    ¬ Collide (permitBodyRules .preliminaryOnly r) (communalBodyRules n) s :=
  fun ⟨_, _, h⟩ => h ⟨.preliminary, true, false⟩ ⟨fun h => Step.noConfusion h, Or.inl rfl, fun _ h => Step.noConfusion h⟩

/-- Control, the reading not taken: two rulings on the fee may stand side by side. -/
theorem no_collision_if_rulings_add_up (t : Task) (r : Reference) (s : Case) :
    ¬ Collide (permitBodyRules t r) (communalBodyRules .several) s := by
  intro ⟨_, _, h⟩
  refine h ⟨.ruling, true, false⟩ ⟨?_, Or.inl rfl, fun h => Number.noConfusion h⟩
  cases t
  · exact rfl
  · exact fun h => Step.noConfusion h

/-- Control: where the service is itself the body responsible, its one ruling honours both laws. -/
theorem no_collision_if_responsible (t : Task) (n : Number) (r : Reference) (s : Case) (hs : responsible s) :
    ¬ Collide (permitBodyRules t r) (communalBodyRules n) s := by
  intro ⟨_, _, h⟩
  refine h ⟨.ruling, false, false⟩ ⟨?_, Or.inr (Or.inr ⟨rfl, hs⟩), fun _ _ => hs⟩
  cases t
  · exact rfl
  · exact fun h => Step.noConfusion h

/-- Control, the reading not taken: the reference to the federal law keeps its rule on who issues the ruling. -/
theorem no_collision_if_reference_keeps_federal_rule (t : Task) (n : Number) (s : Case) :
    ¬ Collide (permitBodyRules t .wholeRegime) (communalBodyRules n) s :=
  fun ⟨⟨_, hx⟩, ⟨hf, _⟩, _⟩ => hx _ (List.Mem.head _) ⟨hf.1, rfl⟩

/-- Control: from the publication of the judgment nothing is claimed. -/
theorem no_collision_after_judgment (t : Task) (n : Number) (r : Reference) (s : Case) (hs : ¬ s.date < ⟨2018, 11, 23⟩) :
    ¬ Collide (permitBodyRules t r) (communalBodyRules n) s :=
  fun ⟨_, ⟨hf, _⟩, _⟩ => hs hf.2.2.2

end BihLaw.Findings.Bih2438
