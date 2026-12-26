import BihLaw.Defects

/-!
# BIH-2355: stateless person of special benefit must enclose proof of the citizenship of the country of origin (state rulebook 67/09 čl. 4 st. 2 tač. b)

Formalized in MH-1771. Pravilnik o postupku prijema u državljanstvo … lica koja se smatraju od naročite koristi … (67/09, a ministry's copy); Zakon o
državljanstvu Bosne i Hercegovine (official consolidated text 22/16); Zakon o strancima (88/15, 34/21, 63/23).

* Rulebook čl. 4 st. 1: the request is filed by the 'lice koje smatra da je od naročite koristi za Bosnu i Hercegovinu'. St. 2: 'Uz zahtjev se prilaže: …
  b) dokaz o državljanstvu zemlje porijekla'. Čl. 5 st. 2 asks the same of persons proposed by the Presidency.
* Law čl. 15: 'Ako se … naturalizacija lica smatra od naročite koristi …, **lice** može steći državljanstvo BiH bez ispunjavanja uslova iz člana 9. stav (1)
  tač. a), b) i f)': any person, not only a citizen of another state.
* Aliens law čl. 6 tač. b: 'lice bez državljanstva je stranac kojeg nijedna država, u skladu s domaćim zakonodavstvom, ne smatra svojim državljaninom';
  tač. c: the country of origin is 'država čije državljanstvo stranac ima ili država u kojoj lice bez državljanstva ima svoje uobičajeno boravište'.

**Why no conduct complies.** Proof that a person is a citizen of a country exists only if that country regards them as its citizen. No country regards a stateless
person so; their country of origin is that of their habitual residence, whose citizenship they do not have.

**Why BIH-1940 (rejected) does not decide this one.** There one list served two groups named in its lead-in, and the disputed paper belonged to one of them, so
each paper could be asked of its own group. Here the lead-in names no groups and no other item is for a stateless person. Where the same list has alternative cases
in mind it writes them: tač. c, 'izvod iz matične knjige vjenčanih, **odnosno** dokaz o slobodnom bračnom stanju'. Tač. b has no such words.

**The reading not taken.** Tač. b asks for the proof only where there is a citizenship to prove. Then everyone can comply (`possible_if_only_from_citizens`).
A body would do well to read it so, in line with čl. 15 of the law, but the item does not say it.

Modelling choices.
* A person is seen by the countries that regard them as a citizen and by their country of origin; the other papers of the list are left out.
* The witness never had a citizenship, so no old certificate can be meant either. A refugee with a citizenship who cannot turn to their country is not claimed:
  for them the paper is hard to get, not impossible.
-/

namespace BihLaw.Findings.Bih2355

open BihLaw

/-- A country, by number. -/
abbrev Country := Nat

structure Applicant where
  /-- the countries that regard the applicant as their citizen -/
  citizenOf : List Country
  /-- aliens law čl. 6 tač. c: the country of citizenship, or for a stateless person that of habitual residence -/
  origin : Country
  deriving DecidableEq, Repr

/-- Aliens law čl. 6 tač. b. -/
def Stateless (a : Applicant) : Prop := a.citizenOf = []

/-- What is enclosed under tač. b: proof of the citizenship of a country, or nothing. -/
abbrev Enclosure := Option Country

/-- The proof can exist only if the country it names regards the applicant as its citizen. -/
def Obtainable (a : Applicant) (e : Enclosure) : Prop := ∀ c, e = some c → c ∈ a.citizenOf

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o postupku prijema u državljanstvo Bosne i Hercegovine lica koja se smatraju od naročite koristi za Bosnu i Hercegovinu",
    gazette := "Službeni glasnik BiH 67/09", article }

/-- Rulebook čl. 4 st. 2 tač. b with čl. 5 st. 2 (quoted above), asked of the applicants of whom `asked` holds. Condition encoded: a request under the rulebook
(every situation). Compliant: proof of the citizenship of the country of origin is enclosed, and it is one that can exist. -/
def encloseFrom (asked : Applicant → Prop) : Norm Applicant Enclosure :=
  { source := rulebook "čl. 4 st. 2 tač. b"
    enacted := 20090826
    scope := asked
    deontic := .duty fun a e => e = some a.origin ∧ Obtainable a e }

/-- As written: of every applicant. -/
def encloseCitizenship : Norm Applicant Enclosure := encloseFrom fun _ => True

/-- No stateless applicant can comply. -/
theorem impossible_for_stateless (a : Applicant) (h : Stateless a) : ImpossibleDutyAt encloseCitizenship a := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro e he
  have hm := he.2 _ he.1
  rw [h] at hm
  cases hm

/-- Witness: a scientist born stateless, whose country of habitual residence never took them as a citizen, files the request. -/
theorem defect : ImpossibleDuty encloseCitizenship := ⟨⟨[], 1⟩, impossible_for_stateless _ rfl⟩

/-- Control: asked only of those who are citizens of their country of origin, the proof can always be enclosed. -/
theorem possible_if_only_from_citizens : ¬ ImpossibleDuty (encloseFrom fun a => a.origin ∈ a.citizenOf) :=
  not_impossibleDuty_of_meetable rfl fun a ha =>
    ⟨some a.origin, rfl, fun c hc => by cases hc; exact ha.1⟩

end BihLaw.Findings.Bih2355
