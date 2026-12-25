import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1916: a submission handed in without the fee in Zapadnohercegovački kanton: not received (ŽZH Zakon o upravnim pristojbama čl. 15 st. 1; Pravilnik o uredskom poslovanju čl. 29 st. 1) vs must be received (FBiH Zakon o upravnom postupku čl. 65 st. 1)

ŽZH Zakon o upravnim pristojbama s Tarifom (8/14, 25/19, 29/21, 23/25):
* čl. 1: fees 'za spise i radnje županijskih tijela uprave, upravnih organizacija, kao i pravnih osoba kojima je županijskim zakonom
  povjereno obavljanje javnih ovlasti'; čl. 8: municipalities and cities charge under their own rules.
* čl. 15 st. 1: 'Podnesci i drugi spisi za koje nije plaćena pristojba, ili nije plaćena u dostatnom iznosu, ne primaju se neposredno od
  stranke, dok stranka ne podnese podnesak za koji je plaćena dostatna pristojba.' St. 2: one that comes by post is received, with a
  reminder to pay in five days.
* čl. 9 and 10: persons and matters free of the fee.

ŽZH Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja (1/21):
* čl. 29 st. 1: 'Uposlenik koji prima podnesak izravno od stranke ne smije odbiti prijam ako je podnesak upućen obvezniku vođenja uredskog
  poslovanja, osim ako podnesak podliježe plaćanju upravne pristojbe, a nije uplaćena propisana pristojba.' St. 2 with čl. 36 st. 2: the
  clerk then acts under the rules on fees and explains the defect to the party.

FBiH Zakon o upravnom postupku (ZUP):
* čl. 1 st. 1: also 'organi uprave kantona, kao i gradske i općinske službe za upravu' act under it in administrative matters. St. 2: a canton
  may adopt supplementary rules of procedure, 'koja moraju biti sukladna ovom zakonu'.
* čl. 2: a matter may be regulated otherwise only 'posebnim federalnim zakonom'.
* čl. 65 st. 1: 'Organ koji je nadležan za prijem podneska, odnosno usmenog priopćenja, dužan je primiti podnesak koji mu se predaje'.
* čl. 67 st. 1: a formal defect is put right afterwards; the submission 'ne može se samo zbog toga odbaciti'.

Reading.
* 'Ne primaju se' is a command to the body, so for cantonal bodies the pair is one of two duties (`conflict`). For the rulebook alone, which
  also binds cities and municipalities, it is a permission against the duty (`rulebook_conflict`).
* Čl. 5 st. 2 of the fee law applies chapter IV of ZUP only 'u pogledu trenutka zaprimanja podneska' and only if the fee law does not say
  otherwise. It does not make čl. 15 give way, so `yields` is not set.

Modelling choices.
* Situation: one submission. Conduct: whether it is received, and whether the defect is explained.
* Dates are left at their defaults: across two legal orders they decide nothing.
-/

namespace BihLaw.Findings.Bih1916

open BihLaw

/-- Whose registry the submission is brought to. -/
inductive Body where
  /-- A body the fee law governs (čl. 1): a cantonal body, or a legal person with powers under a cantonal law. -/
  | cantonal
  /-- A city or a municipality. -/
  | local
  deriving DecidableEq, Repr

/-- A submission brought to a body in the canton. -/
structure Submission where
  body : Body
  /-- It is in an administrative matter, decided under ZUP (čl. 1). -/
  administrativeMatter : Bool
  /-- It is addressed to this body. -/
  addressedToBody : Bool
  /-- The body is competent to receive it. -/
  bodyCompetent : Bool
  /-- The party hands it over in person (false: it came by post). -/
  handedInDirectly : Bool
  /-- A fee is prescribed for such a submission. -/
  feePrescribed : Bool
  /-- The party or the matter is free of the fee (fee law čl. 9, 10; for local bodies their own rules). -/
  exempt : Bool
  /-- The fee is paid in the prescribed amount. -/
  feePaid : Bool
  deriving DecidableEq, Repr

/-- What the clerk does. -/
structure Handling where
  received : Bool
  /-- The defect and its cure are explained to the party. -/
  explained : Bool
  deriving DecidableEq, Repr

def feeLawSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o upravnim pristojbama s Tarifom upravnih pristojbi Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 8/14, 25/19, 29/21, 23/25",
    article }

/-- Fee law čl. 15 st. 1 with čl. 1 (quoted above).

Conditions encoded: a body the law governs; handed over by the party in person; a fee prescribed and not paid, or not in full.
Exception: čl. 9 and 10, persons and matters free of the fee. Compliant: the submission is not received. -/
def notReceived : Norm Submission Handling :=
  { source := feeLawSource "čl. 15 st. 1"
    scope := fun s => s.body = .cantonal ∧ s.handedInDirectly = true ∧ s.feePrescribed = true ∧ s.feePaid = false
    exceptions := [⟨feeLawSource "čl. 9, 10", fun s => s.exempt = true⟩]
    deontic := .duty fun _ h => h.received = false }

/-- Rulebook čl. 29 st. 1 and 2, čl. 36 st. 2 (quoted above): the case after 'osim ako'.

Conditions encoded: handed over by the party in person; addressed to the body; subject to the fee, which is not paid. Exception: a
submission free of the fee (čl. 37). Allowed: to refuse it or to receive it, the defect being explained. -/
def mayRefuse : Norm Submission Handling :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
        act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
        gazette := "Narodne novine Županije Zapadnohercegovačke 1/21",
        article := "čl. 29 st. 1" }
    scope := fun s => s.handedInDirectly = true ∧ s.addressedToBody = true ∧ s.feePrescribed = true ∧ s.feePaid = false
    exceptions := [⟨feeLawSource "čl. 9, 10", fun s => s.exempt = true⟩]
    deontic := .permission fun _ h => h.explained = true }

/-- ZUP čl. 65 st. 1 with čl. 1 st. 1 (quoted above).

Conditions encoded: an administrative matter; the body competent to receive the submission. Compliant: it is received. -/
def mustReceive : Norm Submission Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22",
        article := "čl. 65 st. 1" }
    scope := fun s => s.administrativeMatter = true ∧ s.bodyCompetent = true
    deontic := .duty fun _ h => h.received = true }

/-- An appeal in an administrative matter, handed over in person to the competent body, its fee not paid and no exemption. -/
def appeal (b : Body) : Submission := ⟨b, true, true, true, true, true, false, false⟩

/-- Witness: on the last day for an appeal a party brings it in person to the cantonal ministry competent to receive it, without the fee
that is due. Čl. 15 st. 1 of the fee law forbids receiving it, čl. 65 st. 1 of ZUP commands it. Two legal orders, neither norm yielding:
nothing settles the pair. -/
theorem conflict : GenuineConflict notReceived mustReceive :=
  ⟨appeal .cantonal,
    ⟨⟨⟨rfl, rfl, rfl, rfl⟩, by simp [notReceived, appeal]⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ ⟨h, h'⟩ => Bool.noConfusion (h.symm.trans h')⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The rulebook collides with ZUP too, for either kind of body: it lets the clerk of a municipality refuse the same appeal. -/
theorem rulebook_conflict (b : Body) : GenuineConflictAt mayRefuse mustReceive (appeal b) :=
  ⟨⟨⟨⟨rfl, rfl, rfl, rfl⟩, by simp [mayRefuse, appeal]⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨false, true⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a submission that came by post is outside čl. 15 st. 1, so nothing collides. -/
theorem no_collision_by_post (s : Submission) (h : s.handedInDirectly = false) : ¬ Collide notReceived mustReceive s :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion (h.symm.trans ha.1.2.1)

end BihLaw.Findings.Bih1916
