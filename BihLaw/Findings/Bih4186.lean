import BihLaw.Defeasible

/-!
# BIH-4186: data on a juvenile's conviction, only for criminal proceedings against that person (RS juvenile justice law čl. 57 st. 1) vs to bodies in contact with children (RS law on the register of sexual offenders against children čl. 10 st. 1)

Formalized in MH-3672. The result rests on an open term and on two readings no clause decides.

**The juvenile law** ("J", Službeni glasnik Republike Srpske 13/10, 61/13, 68/20), čl. 57 st. 1: 'Подаци о осуди на казну малољетничког затвора могу се дати само када то тражи суд, тужилаштво, полицијски орган и орган старатељства, а у вези са кривичним
поступком који се води против лица коме је изречена казна малољетничког затвора.'

**The register law** ("R", Službeni glasnik Republike Srpske 28/23):
* čl. 10 st. 1: 'Podaci iz Registra mogu se dati i organima i organizacijama, ustanovama, institucijama i udruženjima koja u obavljanju poslova iz svoje nadležnosti ostvaruju neposredan kontakt sa djecom ako za to postoji opravdan interes'.
* čl. 10 st. 2: these bodies 'obavezni su da prilikom prijema u radni odnos … zatraže … podatak da li je to lice upisano u Registar'.

**The open term** 'opravdan interes' is for the keeper of the Register. That st. 2 orders the question on hiring is the strongest sign that the interest is then justified; the theorem still takes it as a hypothesis.

An answer that the person is in the Register is a datum on the conviction: nobody is entered without one (R čl. 3 to 5, 8 st. 1). An inference.

**Does the Register reach juveniles?** For it: R čl. 3 to 5 name persons finally convicted, without an age; J čl. 57 and 59 call the sentence an 'осуда' held in the criminal record. Against it: R čl. 6, 8 and 16 speak of serving a 'kazna zatvora',
where Krivični zakonik čl. 89 st. 4 names 'zatvora ili maloljetničkog zatvora' apart. `no_collision_if_adults_only` is that reading.

**Priority.** J čl. 11 (as written by 68/20, since it names gazettes of 2017 and 2018): the Krivični zakonik, two other laws 'и други прописи примјењују се ако овим законом није другачије прописано'. J is in force since 1 January 2011 (čl. 201), R since
31 March 2023 (čl. 19), and R has no clause against other laws. The clause and the later date point opposite ways. `settled_if_clause_not_prospective` is the reading on which čl. 11 does not bind a later legislator.
-/

namespace BihLaw.Findings.Bih4186

open BihLaw

/-- A request for data from the criminal record or the Register on one convicted person. -/
structure Request where
  /-- the sentence is juvenile prison -/
  juvenilePrison : Bool
  /-- the person is convicted of an offence of R čl. 3, 4 or 5 -/
  registerOffence : Bool
  /-- asked by a court, prosecutor, police or guardianship body (J čl. 57 st. 1) -/
  byListedBody : Bool
  /-- in connection with criminal proceedings against that person (J čl. 57 st. 1) -/
  forProceedings : Bool
  /-- asked by a body in direct contact with children in its work (R čl. 10 st. 1) -/
  byBodyInContact : Bool
  deriving Repr

/-- Whether the keeper gives the data. -/
abbrev Gives := Bool

/-- Whom the Register reaches. -/
inductive Reach where
  | everyone
  | adultsOnly
  deriving Repr, DecidableEq

def juvenileSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article }

def registerSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o posebnom registru lica pravosnažno osuđenih za krivična djela seksualne zloupotrebe i iskorištavanja djece"
    gazette := "Službeni glasnik Republike Srpske 28/23", article }

/-- `Holds`: the body has a justified interest in the data. -/
def interest : OpenTerm Request :=
  { term := "ako za to postoji opravdan interes", source := registerSource "čl. 10 st. 1"
    decidedBy := "the unit of the Ministry of the Interior that keeps the Register"
    why := "the law gives no measure of the interest; st. 2 orders the question on hiring and so points to one there" }

/-- J čl. 57 st. 1 (quoted above). Condition: a sentence of juvenile prison. Compliant: data are given only to a listed body for proceedings against that person. `overrides`: čl. 11, read as holding against every other regulation. -/
def closed : Norm Request Gives :=
  { source := juvenileSource "čl. 57 st. 1"
    enacted := 20110101
    scope := fun s => s.juvenilePrison = true
    overrides := fun src => src.act ≠ "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"
    deontic := .duty fun s c => c = true → s.byListedBody = true ∧ s.forProceedings = true }

/-- R čl. 10 st. 1 (quoted above). Conditions: data of the Register (on `.adultsOnly`, no juvenile prison), a body in contact with children, a justified interest. Allowed: to give them. -/
def mayGive (r : Reach) : Norm Request Gives :=
  { source := registerSource "čl. 10 st. 1"
    enacted := 20230331
    scope := fun s => s.registerOffence = true ∧ (r = .adultsOnly → s.juvenilePrison = false) ∧ s.byBodyInContact = true ∧ interest.Holds s
    deontic := .permission fun _ c => c = true }

/-- A kindergarten asks about an applicant who served juvenile prison for an offence of čl. 172. -/
def witness : Request := ⟨true, true, false, false, true⟩

/-- J čl. 11 points to the juvenile law. -/
theorem clause_for_juvenile_law : PrevailsBy .express closed (mayGive .everyone) :=
  Or.inr ⟨fun h => absurd h (by decide), rfl, rfl⟩

/-- *Lex posterior* points to the register law. -/
theorem later_register_law : PrevailsBy .posterior (mayGive .everyone) closed :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The witness in words: a person sentenced to juvenile prison for the offence of Krivični zakonik čl. 172 st. 3, committed at 17, applies for work in a kindergarten half a year after release, so the conviction is not yet due for deletion. The
kindergarten must ask whether the applicant is in the Register. If its interest is justified, R čl. 10 st. 1 lets the keeper answer; J čl. 57 st. 1 forbids it, since no criminal proceedings are running and a kindergarten is none of the listed bodies. -/
theorem conflict (h : interest.Holds witness) : GenuineConflict (mayGive .everyone) closed :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Reach.noConfusion h, rfl, h⟩, Norm.applies_of_no_exceptions rfl rfl,
      true, rfl, fun hc => Bool.noConfusion (hc rfl).1⟩,
    fun h => h.2 .express clause_for_juvenile_law, fun h => h.2 .posterior later_register_law⟩

/-! ## Controls -/

/-- The juvenile law's rule is not the special one: it also covers other offences. -/
theorem closed_not_special : ¬ MoreSpecific closed (mayGive .everyone) :=
  fun h => Bool.noConfusion (h.1 { witness with registerOffence := false } rfl).1

/-- If the Register holds only persons sentenced as adults, nothing collides. -/
theorem no_collision_if_adults_only (s : Request) : ¬ Collide (mayGive .adultsOnly) closed s :=
  fun h => Bool.noConfusion (h.2.1.1.symm.trans (h.1.1.2.1 rfl))

/-- A listed body asking for proceedings against the person gets the data under both laws. -/
theorem no_collision_for_proceedings (r : Reach) (s : Request) (h : s.byListedBody = true ∧ s.forProceedings = true) : ¬ Collide (mayGive r) closed s := by
  rintro ⟨_, _, c, _, hn⟩
  exact hn fun _ => h

/-- The other reading of čl. 11: it orders the laws it found in force and does not bind a later legislator. -/
def closedNoClause : Norm Request Gives := { closed with overrides := fun _ => False }

/-- Then the later register law prevails and the pair is no defect. -/
theorem settled_if_clause_not_prospective : Settled (mayGive .everyone) closedNoClause := by
  refine ⟨⟨.posterior, rfl, later_register_law⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact closed_not_special hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih4186
