import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1362, cross-check (MH-1327): who decides an employee's appeal

Second formalization, written without reading `BihLaw.Findings.Bih1362` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the articles in `corpus/`.

* Posavina čl. 76 st. 1: "Vlada uspostavlja Povjerenstvo državne službe za prizive." Čl. 77 st. 1: "Povjerenstvo za prizive
  … odlučuje u drugom stupnju o svim prizivima koji se izjave na rješenja rukovoditelja tijela državne službe, i o prizivima
  koji se izjave na odluke stegovnog vijeća …, i to na zahtjev: a) državnog službenika, namještenika i kandidata …". St. 4:
  its decisions "su konačne".
* FBiH čl. 15 st. 1 and 2: the head decides by "rješenje" on the rights, duties and liability of employees "na osnovu ovog,
  drugih zakona i podzakonskih propisa", so also under a cantonal law. Čl. 16 st. 1: "Protiv rješenja iz stava 2. član 15. ovog
  Zakona namještenik ima pravo da u roku od 15 dana od dana prijema rješenja izjavi žalbu Odboru državne službe za žalbe iz
  člana 65. Zakona o državnoj službi …, ako ovim Zakonom nije drugačije određeno." St. 3: the Board's decision "je konačno".
  The board of čl. 65 is founded by the Government of the Federation (Zakon o državnoj službi čl. 65 st. 1).

The Zakon o državnoj službi no longer covers cantonal bodies (4/12; čl. 74a), but the Board's competence over employees comes
from čl. 16 of the Zakon o namještenicima, whose čl. 1 still names the cantons and municipalities.

Priority: the norms are of different legal orders and neither gives way to the other (Posavina čl. 72 "ako ovim
Zakonom nije drugačije propisano" speaks of its own articles only; the special laws of Posavina čl. 81 and FBiH čl. 73
concern other services), so nothing settles the collision (`unsettled_of_order_ne`). FBiH čl. 79 told the cantons to
repeal their laws on employees ("staviti van snage svoje zakone kojima su uređeni radni odnosi namještenika u
kantonalnim, općinskim i gradskim organima državne službe"); it is no clause on which of two norms to apply.
-/

namespace BihLaw.Findings.Bih1362CrossCheck

open BihLaw

/-- Where the employee works. Posavina čl. 1 st. 2: "Pod tijelima državne službe … podrazumjevaju se županijska i
općinska tijela uprave." FBiH čl. 1: "u organima državne uprave Federacije Bosne i Hercegovine …, kantona, grada i
općina". The services to which both laws apply only correspondingly (Posavina čl. 81, FBiH čl. 73) are left out of
the type, so of both norms alike. -/
inductive Body where
  | posavinaCanton
  | posavinaMunicipality
  | elsewhereInFederation
  deriving Repr, DecidableEq

/-- Posavina čl. 1 st. 1 and 3 and 4, čl. 6 st. 4 ("Ovaj Zakon se ne primjenjuje na policijske službenike
Županije."); FBiH čl. 3 ("Namještenici su osobe koje u organima državne službe obavljaju poslove utvrđene u popisu
iz člana 6. ovog Zakona."). -/
inductive Status where
  | employee
  | civilServant
  | police
  deriving Repr, DecidableEq

/-- An administrative body of the canton or of one of its municipalities. -/
def Body.inPosavina : Body → Bool
  | .elsewhereInFederation => false
  | _ => true

def posavinaSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- What the contested decision is about. `suspension`: preventive suspension (FBiH čl. 68). -/
inductive Matter where
  | employmentRight
  | discipline
  | suspension
  deriving Repr, DecidableEq

/-- An appeal against a first-instance decision. `byHead`: a "rješenje" of the head of the body. `appellant`: whom the
decision concerns. `daysAfterReceipt`: when the appeal was filed. -/
structure Appeal where
  body : Body
  appellant : Status
  matter : Matter
  byHead : Bool
  daysAfterReceipt : Nat
  deriving Repr, DecidableEq

/-- The body that decides the appeal, finally. -/
inductive Decider where
  | cantonalAppealsCommission
  | federalAppealsBoard
  | secondInstanceDisciplinaryCommission
  deriving Repr, DecidableEq

/-- Posavina čl. 77 st. 1 (quoted above): all appeals of employees and civil servants of the canton's bodies against
decisions of the head, or of the disciplinary council. The 15 days are those of čl. 20 st. 4, applied to the rights and
duties of employees by čl. 72. -/
def posavina : Norm Appeal Decider :=
  { source := posavinaSrc "čl. 77 st. 1", enacted := 20131128,
    scope := fun a => a.body.inPosavina = true ∧ (a.appellant = .employee ∨ a.appellant = .civilServant) ∧
      (a.byHead = true ∨ a.matter = .discipline) ∧ a.daysAfterReceipt ≤ 15,
    deontic := .duty fun _ c => c = .cantonalAppealsCommission }

/-- FBiH čl. 16 st. 1 (quoted above), with čl. 1, 3 and 15. "ako ovim Zakonom nije drugačije određeno": čl. 59 st. 1 and
čl. 62 (disciplinary decisions) and čl. 68 st. 2 (suspension) send the appeal to the second-instance commission. -/
def fbih : Norm Appeal Decider :=
  { source := fbihSrc "čl. 16 st. 1", enacted := 20050816,
    scope := fun a => a.appellant = .employee ∧ a.byHead = true ∧ a.daysAfterReceipt ≤ 15,
    exceptions :=
      [{ source := fbihSrc "čl. 59 st. 1", holds := fun a => a.matter = .discipline },
       { source := fbihSrc "čl. 68 st. 2", holds := fun a => a.matter = .suspension }],
    deontic := .duty fun _ c => c = .federalAppealsBoard }

/-- An employee of a cantonal administrative body appeals, ten days after receiving it, against the head's decision on a
right from employment (annual leave, for example). -/
def witness : Appeal :=
  { body := .posavinaCanton, appellant := .employee, matter := .employmentRight, byHead := true, daysAfterReceipt := 10 }

/-- The appeal of the witness falls under both articles; one law gives the final decision to the canton's commission, the
other to the federal board, and one body decides it. -/
theorem conflict : GenuineConflict posavina fbih := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, Or.inl rfl, by decide⟩
  · exact ⟨⟨rfl, rfl, by decide⟩, by simp [fbih, witness]⟩
  · intro c ⟨h₁, h₂⟩
    exact Decider.noConfusion (h₁.symm.trans h₂)

end BihLaw.Findings.Bih1362CrossCheck
