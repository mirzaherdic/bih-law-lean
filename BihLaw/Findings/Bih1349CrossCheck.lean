import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1349, cross-check (MH-1327): fixed-term employment of an employee without a public advertisement

Second formalization, written without reading `BihLaw.Findings.Bih1349` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the articles in `corpus/`.

* Posavina čl. 35 (civil servants), extended to employees by čl. 72 ("radni odnos na određeno vrijeme … primjenjuju se i
  na namještenike u tijelima državne službe, ako ovim Zakonom nije drugačije propisano"; chapter III has no other rule on
  fixed terms). St. 1: replacing an absent person, or extraordinary, temporary, occasional or temporarily increased work.
  St. 2: by public competition. St. 4: "Iznimno, prijem državnog službenika u radni odnos na određeno vrijeme do tri
  mjeseca može se obaviti bez javnog natječaja u slučaju kada se zbog žurnog i neodložnog obavljanja određenih poslova
  nije mogao blagovremeno provesti javni natječaj i taj radni odnos se ne može produžiti bez provođenja javnog natječaja."
* FBiH čl. 30 st. 1 and 6: the same two grounds. St. 7: "Postupak prijema namještenika u radni odnos na određeno vrijeme
  provodi se prema odredbama čl. od 23. do 26. ovog Zakona." Čl. 23 is the public advertisement; čl. 74 st. 1 tač. 8 fines
  a head who "zasnuje radni odnos na određeno vrijeme suprotno odredbama člana 30." The law has no exception for
  urgent or short work.

Priority: the norms are of different legal orders and neither gives way to the other (Posavina čl. 72 "ako ovim
Zakonom nije drugačije propisano" speaks of its own articles only; the special laws of Posavina čl. 81 and FBiH čl. 73
concern other services), so nothing settles the collision (`unsettled_of_order_ne`). FBiH čl. 79 told the cantons to
repeal their laws on employees ("staviti van snage svoje zakone kojima su uređeni radni odnosi namještenika u
kantonalnim, općinskim i gradskim organima državne službe"); it is no clause on which of two norms to apply.
-/

namespace BihLaw.Findings.Bih1349CrossCheck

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

/-- Posavina čl. 35 st. 1; FBiH čl. 30 st. 1 and st. 6. -/
inductive Ground where
  | replacement
  | temporaryWork
  | other
  deriving Repr, DecidableEq

/-- Taking a person into fixed-term employment. `months`: the agreed term. `extension`: it prolongs an employment made
without competition. `vacantPostForWork`: a vacant employee post covers the same work (FBiH čl. 30 st. 4 then bars a
fixed term). `unionOpinion`: the opinion of FBiH čl. 30 st. 3 was obtained. -/
structure Hiring where
  body : Body
  status : Status
  ground : Ground
  months : Nat
  extension : Bool
  vacantPostForWork : Bool
  unionOpinion : Bool
  deriving Repr, DecidableEq

/-- The procedure used: whether the post was publicly advertised (a "javni natječaj", "javni oglas"). -/
structure Procedure where
  publiclyAdvertised : Bool
  deriving Repr, DecidableEq

/-- Whether the work was so urgent that a competition could not be held in time. -/
def urgent : OpenTerm Hiring :=
  { term := "zbog žurnog i neodložnog obavljanja određenih poslova nije mogao blagovremeno provesti javni natječaj",
    source := posavinaSrc "čl. 35 st. 4",
    decidedBy := "rukovoditelj tijela državne službe, a po prizivu Povjerenstvo za prizive",
    why := "the law gives no measure of urgency nor of the time a competition takes" }

/-- Posavina čl. 35 st. 4 with st. 1 and čl. 72 and 1 (quoted above): an employee or civil servant, on a ground of st. 1,
for up to three months, not an extension, where the work is urgent. The hiring may be done without a competition. -/
def posavina : Norm Hiring Procedure :=
  { source := posavinaSrc "čl. 35 st. 4", enacted := 20131128,
    scope := fun h => h.body.inPosavina = true ∧ (h.status = .employee ∨ h.status = .civilServant) ∧
      (h.ground = .replacement ∨ h.ground = .temporaryWork) ∧ h.months ≤ 3 ∧ h.extension = false ∧ urgent.Holds h,
    deontic := .permission fun _ c => c.publiclyAdvertised = false }

/-- FBiH čl. 30 st. 7 with čl. 23 st. 1 and čl. 1 and 3 (quoted above): every fixed-term hiring of an employee, on whichever
ground, goes through the public advertisement. St. 3 and 4 are conditions for a lawful fixed term, not of st. 7. -/
def fbih : Norm Hiring Procedure :=
  { source := fbihSrc "čl. 30 st. 7", enacted := 20050816,
    scope := fun h => h.status = .employee,
    deontic := .duty fun _ c => c.publiclyAdvertised = true }

/-- An employee taken on by a cantonal body for two months of temporary work. Everything else the federal law asks for a
fixed term is met: no vacant post covers the work and the union gave its opinion. -/
def witness : Hiring :=
  { body := .posavinaCanton, status := .employee, ground := .temporaryWork, months := 2, extension := false,
    vacantPostForWork := false, unionOpinion := true }

/-- If the work is urgent in the sense of Posavina čl. 35 st. 4, that law lets the canton hire the employee of the witness
without a competition, while FBiH čl. 30 st. 7 requires the public advertisement. -/
theorem conflict (h : Determined [urgent] witness) : GenuineConflict posavina fbih :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl
        ⟨rfl, Or.inl rfl, Or.inr rfl, by decide, rfl, h urgent (List.mem_singleton.2 rfl)⟩,
      Norm.applies_of_no_exceptions rfl rfl,
      ⟨false⟩, rfl, by simp⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1349CrossCheck
