import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1898, cross-check (MH-1728)

Second formalization, written without reading `BihLaw.Findings.Bih1898` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**The law.** Zakon o putnim ispravama čl. 22 st. 1 tač. a: a person refused a travel document "u smislu člana 21. ovog zakona ili
iz drugih razloga" may "se žali Vijeću ministara Bosne i Hercegovine ako je o odbijanju zahtjeva odlučio nadležni organ Bosne i
Hercegovine". Čl. 24 st. 2 tač. a: on the appeal against a seizure 'u smislu člana 23.' decides "Vijeće ministara … kada je
putnu ispravu izdao nadležni organ Bosne i Hercegovine". Both cover the documents of refugees and stateless persons (čl. 4
st. 3), issued by the Ministry of Security (čl. 13 st. 4), for stateless persons by its Service (Zakon o strancima čl. 42 st. 2).

**The rulebooks.** Čl. 8 st. 2 of each: the person refused, or whose document was seized or annulled, "može izjaviti žalbu
Žalbenom Vijeću pri Vijeću ministara Bosne i Hercegovine".

**Two bodies.** The Appeals Council is not the Council of Ministers under another name: the state law on access to information
calls it a legal person ("pravno je lice za rješavanje po žalbi u drugostepenom postupku", čl. 5 st. 1 tač. r), and the
Zakon o upravnom postupku names the two apart (čl. 214 st. 4, čl. 215 st. 1).

**The law on administrative procedure.** Its čl. 215 st. 1 gives appeals against first-instance decisions of the
administration of BiH to the Appeals Council. It is a law, later than 4/97, and says what the rulebooks say. It does not
displace čl. 22 and 24: where a law lays down a special procedure "postupa se po odredbama tog zakona" (čl. 3), and by the
laws of the field "određuje se i organ koji će rješavati po žalbi" (čl. 214 st. 3). Those clauses are an exception of
čl. 215 st. 1 (`zup_gives_way`). Against this reading: st. 2 and 3 of čl. 215 add "ako
posebnim zakonom nije određen drugi organ", st. 1 does not. If st. 1 were meant without exception, the later general law
would stand against the earlier special one, unsettled (`zup_without_exception_conflict`).


**Dates.** Zakon o azilu: 11/16 of 19. 2. 2016, in force on the eighth day (čl. 83), 27. 2. 2016. Rulebook 65/16 of
2. 9. 2016, in force 10. 9. 2016 (čl. 17). Zakon o putnim ispravama: 4/97 of 23. 12. 1997, in force 31. 12. 1997
(čl. 35), last amended by 60/13; čl. 22 is of 4/97. Zakon o upravnom postupku:
29/02, `zupEnacted`. The dates decide nothing between a law and a bylaw.
-/

namespace BihLaw.Findings.Bih1898CrossCheck

open BihLaw

/-- What the appeal is against. -/
inductive Act where
  | refusal
  | seizure
  | annulment
  deriving Repr, DecidableEq

/-- Whose document. -/
inductive Document where
  | refugee
  | stateless
  /-- any other travel document of the law -/
  | other
  deriving Repr, DecidableEq

/-- An appeal in an administrative matter. -/
structure Situation where
  /-- the matter is a travel document under the Zakon o putnim ispravama -/
  travelDocument : Bool
  document : Document
  act : Act
  /-- decided, and the document issued, by a competent body of BiH (not of an entity or of Brčko) -/
  bodyOfBiH : Bool
  /-- a seizure on a ground of čl. 23 of the law (rulebooks čl. 12 st. 1 tač. a and b are its tač. a and b) -/
  groundOfArt23 : Bool
  deriving Repr, DecidableEq

/-- The body that decides the appeal. -/
inductive Body where
  | vijeceMinistara
  | zalbenoVijece
  deriving Repr, DecidableEq

def travelSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
    article := article }

/-- Law čl. 22 st. 1 tač. a and čl. 24 st. 2 tač. a: the Council of Ministers decides the appeal against a refusal by a body
of BiH, and against a seizure of čl. 23 of a document such a body issued. An annulment is not named. -/
def travel : Norm Situation Body :=
  { source := travelSource "čl. 22 st. 1 tač. a; čl. 24 st. 2 tač. a", enacted := 19971231,
    scope := fun s => s.travelDocument = true ∧ s.bodyOfBiH = true ∧
      (s.act = .refusal ∨ (s.act = .seizure ∧ s.groundOfArt23 = true)),
    deontic := .duty fun _ b => b = .vijeceMinistara }

/-- Čl. 8 st. 2 of a rulebook of 65/16, for the document it regulates. -/
def rulebook (title : String) (d : Document) : Norm Situation Body :=
  { source := { jurisdiction := .state, rank := .bylaw, act := title, gazette := "Službeni glasnik BiH 65/16",
                article := "čl. 8 st. 2" },
    enacted := 20160910,
    scope := fun s => s.travelDocument = true ∧ s.bodyOfBiH = true ∧ s.document = d,
    deontic := .duty fun _ b => b = .zalbenoVijece }

def refugeeRulebook := rulebook "Pravilnik o putnoj ispravi za izbjeglice" .refugee
def statelessRulebook := rulebook "Pravilnik o putnoj ispravi za lice bez državljanstva" .stateless

/-- Zakon o upravnom postupku, 29/02: a lower bound, as the corpus does not give the day in 2002; only the order after 4/97
matters here. -/
def zupEnacted : Nat := 20020101

def zupSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article := article }

/-- Zakon o upravnom postupku čl. 215 st. 1. Exception: the matters in which the law of the field names the body that
decides the appeal (čl. 3, čl. 214 st. 3); for this finding, those of `travel`. -/
def zup : Norm Situation Body :=
  { source := zupSource "čl. 215 st. 1", enacted := zupEnacted,
    scope := fun s => s.bodyOfBiH = true,
    exceptions := [ { source := zupSource "čl. 3; čl. 214 st. 3", holds := travel.scope } ],
    deontic := .duty fun _ b => b = .zalbenoVijece }

/-- The same with čl. 215 st. 1 read as admitting no other body: the reading not taken. -/
def zupWithoutException : Norm Situation Body := { zup with exceptions := [] }

theorem unsettled (title : String) (d : Document) :
    ¬ Settled travel (rulebook title d) ∧ ¬ Settled (rulebook title d) travel :=
  unsettled_of_rank_ne (by simp [travel, travelSource, rulebook]) (fun h => h) (fun h => h)

/-- The Ministry of Security refuses a refugee a travel document. -/
def refusal : Situation := ⟨true, .refugee, .refusal, true, false⟩
/-- A stateless person's travel document is seized because another person used it. -/
def seizure : Situation := ⟨true, .stateless, .seizure, true, true⟩

theorem clash (title : String) (d : Document) (s : Situation) :
    Deontic.Clash travel.deontic (rulebook title d).deontic s := by
  intro b h
  have h1 : b = .vijeceMinistara := h.1
  have h2 : b = .zalbenoVijece := h.2
  rw [h1] at h2; cases h2

/-- The Ministry of Security refuses a refugee's application. By the law the Council of Ministers decides the appeal; by the
rulebook the Appeals Council, another body, does. -/
theorem conflict : GenuineConflict travel refugeeRulebook :=
  ⟨refusal, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, clash _ _ _⟩, unsettled _ _⟩

/-- The same for a stateless person's document, here on a seizure. -/
theorem conflict_stateless : GenuineConflict travel statelessRulebook :=
  ⟨seizure, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr ⟨rfl, rfl⟩⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, clash _ _ _⟩, unsettled _ _⟩

/-- Čl. 215 st. 1 of the law on administrative procedure does not reach an appeal for which the travel documents law names
the body, so it neither collides with that law nor supports the rulebooks there. -/
theorem zup_gives_way (s : Situation) (h : travel.applies s) : ¬ zup.applies s :=
  fun hz => hz.2 _ (List.mem_cons_self ..) h.1

/-- On the reading not taken the two laws themselves would collide, unsettled: the travel documents law is the special
one, the law on administrative procedure the later one. -/
theorem zup_without_exception_conflict : GenuineConflict travel zupWithoutException := by
  refine ⟨refusal, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
    Norm.applies_of_no_exceptions rfl rfl, fun b h => ?_⟩, unsettled_specialis_posterior ?_ ?_⟩
  · have h1 : b = .vijeceMinistara := h.1
    have h2 : b = .zalbenoVijece := h.2
    rw [h1] at h2; cases h2
  · exact ⟨rfl, rfl, fun t h => h.2.1, ⟨false, .other, .refusal, true, false⟩, rfl, fun h => nomatch h.1⟩
  · exact ⟨rfl, rfl, by simp [zupWithoutException, zup, zupSource, travel, travelSource], by decide, by decide⟩

end BihLaw.Findings.Bih1898CrossCheck
