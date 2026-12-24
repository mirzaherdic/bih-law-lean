import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1746 (rejected): a works leader without a personal authorisation: the contractor's staff may include an engineer with 180 ECTS (čl. 62 st. 5 tač. b), and the works are entrusted only to a person with an authorisation (čl. 5 st. 1 tač. m, 11 tač. c, 79 st. 1)

FBiH Uredba o uređenju gradilišta, obaveznoj dokumentaciji na gradilištu i sudionicima u građenju (Službene novine Federacije BiH
25a/22, 42/22, 93/22, 33/24, 59/25; not an official consolidated text). Decided in MH-1274.

* Čl. 62 st. (1): "Uslovi za izdavanje ovlaštenja za izvođenje radova i zahvata u prostoru odnose se na: a) minimalan broj stručnih lica i
  njihovu stručnu osposobljenost u rukovođenju radovima". St. (3): "Izvođač ispunjava uslove stručne osposobljenosti … ako zapošljava: a)
  najmanje dvije osobe koje ispunjavaju uslove za voditelja radova pojedine faze" (six in st. (2), one in st. (4)).
* Čl. 62 st. (5): "Voditelj radova iz stava (2) tačka a), stava (3) tačka a) i stava (4) tačka a) ovog člana mora biti: a) stručno lice s
  ovlaštenjem za fizičke osobe, ili b) inženjer VI. stepen/bachelor 180 ECTS bodova s minimalno 8 (osam) godina radnog iskustva i položenim
  stručnim ispitom."
* Čl. 5 st. (1) tač. m): "Voditelj radova … je ovlašteno fizičko lice u ovlaštenom pravnom licu koje je imenovano po ugovoru za radove
  izvođenja".
* Čl. 11 tač. c): on the site "akt o imenovanju odgovorne osobe s ovlaštenjem za fizičke osobe (voditelja građenja i/ili voditelja faze
  građenja) … a isti moraju biti na popisu stručnih osoba u rješenju kojim je dato ovlaštenje pravnom licu".
* Čl. 79 st. (1): a contractor is fined "ako povjeri poslove izvođenja fizičkom licu u pravnoj licu koje ne posjeduje ovlaštenje za fizička
  lica iz čl. 45. i 48. stava (2) ove uredbe".

**Why it is no conflict.** The provisions speak of two different acts of the contractor.

* Čl. 62 says whom it must *employ* to get its own authorisation. Its heading is "Uslovi za izdavanje ovlaštenja izvođaču radova", and st. (5)
  defines only the works leader "iz stava (2) tačka a), stava (3) tačka a) i stava (4) tačka a) ovog člana", the persons counted there. Čl.
  65 st. (3) lists the proofs for the same persons in the same request.
* Čl. 5, 11, 71 st. (2) and 79 say whom it *appoints* on a site. Čl. 11 tač. c) keeps the two apart itself: the appointed leader has the
  personal authorisation **and** is on the list of staff. Being on the list is not enough.

Čl. 62 st. (5) is moreover a duty with two alternatives ("mora biti: a) … ili b) …"), and it nowhere lets the second person lead a site. A
contractor honours both by appointing an authorised leader, whomever it counts (`both_honoured_with_engineer`), so in no situation do the
norms collide (`not_genuine`; as a permission to count the engineer: `not_genuine_as_permission`).

**The argument against** (a contractor whose counted leaders are all of the second kind has an authorisation it cannot use on a site until it
employs an authorised leader and has the list changed, čl. 67 st. (2)) shows an awkward rule, not two norms that cannot both be met.

**The reading not taken** (`conflict_if_62_lets_lead`): if čl. 62 st. (5) also let the engineer lead the works, čl. 79 would punish what it allows.
-/

namespace BihLaw.Findings.Bih1746

open BihLaw

/-- A person named works leader. -/
inductive Leader where
  /-- holds the authorisation for natural persons (čl. 48 st. 2) -/
  | authorised
  /-- level VI or 180 ECTS, eight years of experience, the professional exam, no authorisation (čl. 62 st. 5 tač. b) -/
  | engineer180
  /-- neither -/
  | other
  deriving Repr, DecidableEq

/-- A contractor under the decree. -/
structure Contractor where
  /-- asks for or holds an authorisation to carry out works (čl. 61, 62) -/
  needsAuthorisation : Bool
  /-- carries out works on a building the federal Ministry permits (čl. 2) -/
  carriesOutWorks : Bool
  deriving Repr

/-- What the contractor does. -/
structure Conduct where
  /-- whom it counts as works leader among the staff for its authorisation -/
  counted : Leader
  /-- whom, if anyone, it appoints to lead works on a site -/
  entrusted : Option Leader
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o uređenju gradilišta, obaveznoj dokumentaciji na gradilištu i sudionicima u građenju",
    gazette := "Službene novine Federacije BiH 25a/22, 42/22, 93/22, 33/24, 59/25", article }

/-- Čl. 62 st. 5 (quoted above). Condition encoded: the contractor needs the authorisation. Compliant: the works leader it counts is of the kind
in tač. a or tač. b. -/
def staff : Norm Contractor Conduct :=
  { source := src "čl. 62 st. 5"
    scope := fun k => k.needsAuthorisation = true
    deontic := .duty fun _ c => c.counted = .authorised ∨ c.counted = .engineer180 }

/-- Čl. 79 st. 1, with čl. 5 st. 1 tač. m and čl. 11 tač. c (quoted above). Condition encoded: the contractor carries out works under the decree.
Compliant: whoever it appoints to lead them has the personal authorisation. -/
def entrusting : Norm Contractor Conduct :=
  { source := src "čl. 79 st. 1"
    scope := fun k => k.carriesOutWorks = true
    deontic := .duty fun _ c => ∀ l, c.entrusted = some l → l = .authorised }

/-- A contractor that counts the engineer and appoints an authorised leader honours both norms. -/
theorem both_honoured_with_engineer (k : Contractor) :
    ∃ c : Conduct, c.counted = .engineer180 ∧ c.entrusted = some .authorised ∧
      (c.counted = .authorised ∨ c.counted = .engineer180) ∧ (∀ l, c.entrusted = some l → l = .authorised) ∧
      ¬ Collide staff entrusting k :=
  have h : ∀ l, some Leader.authorised = some l → l = .authorised := fun _ e => (Option.some.inj e).symm
  ⟨⟨.engineer180, some .authorised⟩, rfl, rfl, Or.inr rfl, h,
    fun ⟨_, _, hc⟩ => hc ⟨.engineer180, some .authorised⟩ ⟨Or.inr rfl, h⟩⟩

/-- In no situation is there a genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict staff entrusting := by
  intro ⟨k, hc, _⟩
  obtain ⟨_, _, _, _, _, hn⟩ := both_honoured_with_engineer k
  exact hn hc

/-- Čl. 62 st. 5 tač. b as a permission: the contractor may count the engineer. It says nothing on appointing them. -/
def mayCount : Norm Contractor Conduct :=
  { source := src "čl. 62 st. 5"
    scope := fun k => k.needsAuthorisation = true
    deontic := .permission fun _ c => c.counted = .engineer180 ∧ c.entrusted = none }

/-- Counting the engineer entrusts no works, so čl. 79 does not forbid what čl. 62 allows. -/
theorem not_genuine_as_permission : ¬ GenuineConflict mayCount entrusting := by
  intro ⟨_, ⟨_, _, c, ⟨_, h2⟩, hn⟩, _⟩
  exact hn fun l hl => Option.noConfusion (h2.symm.trans hl)

/-- The reading **not** taken: čl. 62 st. 5 tač. b lets the engineer lead works too. -/
def mayLead : Norm Contractor Conduct :=
  { source := src "čl. 62 st. 5"
    scope := fun k => k.needsAuthorisation = true
    deontic := .permission fun _ c => c.counted = .engineer180 ∧ c.entrusted = some .engineer180 }

/-- Under that reading čl. 79 would punish what čl. 62 allows. -/
theorem conflict_if_62_lets_lead : ∃ k, Collide mayLead entrusting k :=
  ⟨⟨true, true⟩, Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨.engineer180, some .engineer180⟩, ⟨rfl, rfl⟩, fun h => Leader.noConfusion (h _ rfl)⟩

end BihLaw.Findings.Bih1746
