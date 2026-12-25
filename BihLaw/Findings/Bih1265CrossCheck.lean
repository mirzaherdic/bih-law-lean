import BihLaw.Defeasible

/-!
# BIH-1265, cross-check (MH-1526)

Written from the finding's claim and the articles in `corpus/` only, before the first module was opened.

An institute asks to be entered in the register of research organisations of Tuzlanski kanton. The state
instruction (Službeni glasnik BiH 17/15) lets the required number of researchers be proved with employment
contracts **or** statements of intent to enter employment. The cantonal rulebook (15/18, 18/22) requires proof
that the organisation **has** the number in full-time employment.
-/

namespace BihLaw.Findings.Bih1265CrossCheck

/-- The institutes for which the rulebook fixes a number of researchers, by the law's own split (Zakon o
naučnoistraživačkom radu čl. 38, 39, 40, 41; Pravilnik čl. 3 st. 2 tač. c and st. 3). -/
inductive Institute where
  /-- 'Naučnoistraživački institut' outside the social sciences and humanities. -/
  | research
  /-- 'Naučnoistraživački institut u oblasti društvenih i humanističkih nauka'. -/
  | socialResearch
  /-- 'Istraživačkorazvojni institut'. -/
  | development
  deriving DecidableEq

/-- An organisation before the cantonal ministry. -/
structure Situation where
  /-- `none`: another research organisation (a research centre, čl. 53 of the law; an association, čl. 55), for
  which the rulebook names no number of its own. -/
  institute : Option Institute
  /-- The organisation, or its founder, files an application for entry (Pravilnik čl. 4 st. 1 and 2). -/
  appliesForEntry : Bool
  /-- The register is the one the ministry of Tuzlanski kanton keeps (Pravilnik čl. 1 st. 2). -/
  tuzlaRegister : Bool

/-- What the application attaches for one researcher to show the tie with the organisation. -/
inductive Tie where
  /-- 'ugovor o radu' in force; `fullTime`: 'sa punim radnim vremenom'. -/
  | contract (fullTime : Bool)
  /-- 'iskaz namjere o zasnivanju radnog odnosa': no employment yet. -/
  | intent
  deriving DecidableEq

/-- One researcher named in the application. -/
structure Researcher where
  tie : Tie
  /-- 'kompetentan' for the institute's field. -/
  competent : Bool
  /-- 'u naučnom zvanju' (čl. 67 st. 1 tač. b of the law). -/
  scientificTitle : Bool
  /-- 'u zvanju istraživač saradnik ili višem zvanju' (čl. 67 st. 1; every scientific title is higher). -/
  associateOrHigher : Bool
  /-- 'biografije i bibliografije naučnih radnika' attached (Uputstvo čl. 5 st. 1 tač. b). -/
  biography : Bool

/-- The conduct: the evidence of the number of researchers an application attaches. -/
abbrev Evidence := List Researcher

/-- The required number, met by the researchers for whom `counts` holds. Pravilnik čl. 3 st. 2 tač. c: 'najmanje
četiri naučna radnika kompetentna za oblast nauke kojom se institut bavi, od kojih dva istraživača u naučnom zvanju
i dva istraživača u zvanju istraživač saradnik ili višem zvanju / … najmanje pet naučnih radnika … od kojih najmanje
dva naučna radnika u naučnom zvanju i najmanje tri naučna radnika u zvanju istraživač saradnik ili višem zvanju';
st. 3: 'najmanje dva naučna radnika, kompetentnih za oblast kojom se institut bavi, od kojih najmanje jednog
istraživača u naučnom zvanju'. The same numbers stand in čl. 39 st. 1 tač. c and st. 2 and čl. 41 st. 1 tač. c of
the law. -/
def NumberMet (i : Institute) (counts : Researcher → Bool) (e : Evidence) : Prop :=
  let ok := e.filter fun r => counts r && r.competent
  let sci := (ok.filter (·.scientificTitle)).length
  let assoc := (ok.filter fun r => r.scientificTitle || r.associateOrHigher).length
  match i with
  | .research => 4 ≤ assoc ∧ 2 ≤ sci
  | .socialResearch => 2 ≤ ok.length ∧ 1 ≤ sci
  | .development => 5 ≤ assoc ∧ 2 ≤ sci

/-- Uputstvo čl. 5 st. 1 tač. a: an employment contract (of any working time) or a statement of intent. -/
def stateTie (r : Researcher) : Bool :=
  match r.tie with
  | .contract _ => true
  | .intent => true

/-- Pravilnik čl. 4 st. 3: 'u radnom odnosu sa punim radnim vremenom ima'. A statement of intent shows that the
person is not yet employed. -/
def employedFullTime (r : Researcher) : Bool :=
  match r.tie with
  | .contract full => full
  | .intent => false

def instruction : String :=
  "Uputstvo o metodološkim okvirima i principima za izradu pravilnika o minimalnim uvjetima za obavljanje naučnoistraživačke djelatnosti i bavljenje naučnoistraživačkim radom"

def rulebook : String :=
  "Pravilnik o uslovima i postupku upisa naučnoistraživačkih organizacija u Registar naučnoistraživačkih organizacija"

/-- **Uputstvo čl. 2 st. 2 tač. d, čl. 5 st. 1.**

Scope: čl. 2 st. 1 'Nadležna ministarstva za nauku u entitetima i kantonima … provode postupak upisa u odgovarajuće
registre naučnoistraživačkih organizacija'; st. 2 'Uz zahtjev za upis u registar dostavlja se sljedeće: … d) dokaze
o osiguranom potrebnom broju naučnih radnika u skladu sa članom 5.' So: every organisation that applies for entry
in such a register. No kind of organisation is left out.

Content: čl. 5 st. 1 'Dokazi o osiguranom potrebnom broju naučnih radnika sadrže: a) ugovore o radu naučnih radnika
sa naučnom organizacijom ili iskaze namjere o zasnivanju radnog odnosa sa naučnom organizacijom; b) biografije i
bibliografije naučnih radnika.' The 'ili' leaves the choice to the applicant. The instruction gives no number
('potrebnom broju'), so the canton's number is used for both norms. The numbers therefore play no part in the
conflict; only the way of proving them does.

It binds the canton: Okvirni zakon (43/09) čl. 12 st. 2 'Entiteti, kantoni i Brčko Distrikt … dužni su, sukladno
naputcima … donijeti svoje pravilnike'; Uputstvo čl. 6 'Nadležna ministarstva za nauku u entitetima i kantonima …
donijet će ili uskladiti postojeće propise … u skladu sa ovim uputstvom'. It has no clause yielding to cantonal
law. In force 3. 3. 2015 (čl. 7; published 2. 3. 2015). -/
def intentSuffices : Norm Situation Evidence where
  source := {
    jurisdiction := .state
    rank := .bylaw
    act := instruction
    gazette := "Službeni glasnik BiH 17/15"
    article := "čl. 5 st. 1 tač. a; čl. 2 st. 2 tač. d" }
  enacted := 20150303
  scope := fun s => s.appliesForEntry = true
  deontic := .permission fun s e =>
    (∀ r ∈ e, r.biography = true) ∧ ∀ i, s.institute = some i → NumberMet i stateTie e

/-- **Pravilnik čl. 4 st. 3 (sixth item), with čl. 3 st. 2 tač. c and st. 3.**

Scope: čl. 4 st. 1 'Postupak upisa pokreće se podnošenjem zahtjeva', st. 2 the applicant is the organisation 'ili
njen osnivač'; čl. 1 st. 2 the register of the ministry of Tuzlanski kanton; the numbers of čl. 3 are those of the
institutes.

Content: čl. 4 st. 3 'Uz zahtjev se prilaže sljedeća dokumentacija: … dokaz da naučnoistraživačka organizacija u
radnom odnosu sa punim radnim vremenom ima potreban broj naučnih radnika u skladu sa članom 3. stav (2) tačka c),
odnosno stav (3) ovog pravilnika'. An application without it is completed within the time set or dismissed (čl. 5
st. 2 and 4).

No exception: neither the rulebook nor the law (čl. 39, 41, 59, 60) accepts future employment. Čl. 59 st. 3 of the
law, on foreign organisations not in the register, concerns funding and not entry. The rulebook does not mention the
instruction and has no clause yielding to it. In force 19. 10. 2018 (čl. 22); the item was rewritten by 18/22 čl. 3,
in force 30. 9. 2022. -/
def employmentProved : Norm Situation Evidence where
  source := {
    jurisdiction := .canton "Tuzlanski"
    rank := .bylaw
    act := rulebook
    gazette := "Službene novine Tuzlanskog kantona 15/18, 18/22"
    article := "čl. 4 st. 3; čl. 3 st. 2 tač. c" }
  enacted := 20220930
  scope := fun s => s.appliesForEntry = true ∧ s.tuzlaRegister = true ∧ s.institute.isSome = true
  deontic := .duty fun s e => ∀ i, s.institute = some i → NumberMet i employedFullTime e

/-- An application of an institute of kind `i` to the Tuzla ministry. -/
def application (i : Institute) : Situation :=
  { institute := some i, appliesForEntry := true, tuzlaRegister := true }

/-- A competent researcher in a scientific title, with a biography and bibliography. -/
def researcher (t : Tie) : Researcher :=
  { tie := t, competent := true, scientificTitle := true, associateOrHigher := true, biography := true }

/-- Neither norm is settled over the other: they belong to different legal orders and neither yields. -/
theorem unsettled :
    ¬ Settled intentSuffices employmentProved ∧ ¬ Settled employmentProved intentSuffices :=
  unsettled_of_order_ne (by simp [intentSuffices, employmentProved]) (fun h => h) (fun h => h)

/-- The collision is there for each kind of institute: five statements of intent meet the instruction for all
three and the rulebook for none. -/
theorem conflict_at (i : Institute) :
    GenuineConflictAt intentSuffices employmentProved (application i) := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    List.replicate 5 (researcher .intent), ⟨?_, ?_⟩, ?_⟩, unsettled⟩
  · intro r hr
    rw [List.eq_of_mem_replicate hr]
    rfl
  · intro j _
    cases j <;> simp [NumberMet, stateTie, researcher, List.replicate]
  · intro h
    have h := h i rfl
    cases i <;> simp [NumberMet, employedFullTime, researcher, List.replicate] at h

/-- **Conflict.** Witness: a research institute in, say, the natural sciences applies to the ministry of Tuzlanski
kanton for entry in the register and attaches, with their biographies and bibliographies, statements of five
competent researchers in scientific titles that they intend to enter employment with it. Both articles govern the
application: the instruction speaks of every application for entry in a register of a cantonal ministry, the
rulebook of applications of institutes to this one. Under the instruction the number of researchers is proved;
under the rulebook the required proof is missing, and the application is dismissed if it is not supplied. -/
theorem conflict : GenuineConflict intentSuffices employmentProved :=
  ⟨application .research, conflict_at .research⟩

/-- The two can be honoured together by an applicant that already employs the researchers full time, so this is a
conflict of a permission with a duty and not of two duties: the canton takes away one of the two proofs. -/
theorem contracts_meet_both (i : Institute) :
    let e := List.replicate 5 (researcher (.contract true))
    (∀ r ∈ e, r.biography = true) ∧ NumberMet i stateTie e ∧ NumberMet i employedFullTime e := by
  refine ⟨fun r hr => by rw [List.eq_of_mem_replicate hr]; rfl, ?_, ?_⟩ <;>
    cases i <;> simp [NumberMet, stateTie, employedFullTime, researcher, List.replicate]

end BihLaw.Findings.Bih1265CrossCheck
