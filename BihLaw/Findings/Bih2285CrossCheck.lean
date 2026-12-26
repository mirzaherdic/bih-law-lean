import BihLaw.Defeasible

/-!
# BIH-2285, cross-check (MH-2103)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A juvenile took part in an offence with an adult and, after the preparatory procedure, the juvenile judge joined the two
proceedings. The FBiH courts law gives the first-instance trial 'u svim krivičnim postupcima protiv maloljetnika' to the
municipal court (čl. 27 tač. 1 a); the FBiH juvenile law gives it, exactly in the joined case, to the court of second
instance (čl. 15 st. 2 with čl. 79 st. 2).

**Readings**

* The joined case is still a criminal procedure against a juvenile: čl. 79 st. 2 speaks of 'postupak prema maloljetniku'
  that is joined, and st. 6 keeps the juvenile's provisions applying to that person.
* The exception 'ako posebnim zakonom nije određena nadležnost drugog suda' stands in the first indent of čl. 27 tač. 1 a)
  (offences punishable by a fine or up to 10 years) only, not in the indent on juveniles.
* 'Sud drugog stepena' is the cantonal court: the first instance for juveniles is the municipal court whatever the
  penalty (juvenile law čl. 15 st. 1; courts law čl. 27), and the cantonal court decides 'o žalbama protiv odluka
  općinskih sudova' (courts law čl. 28 tač. 2 a).
* 'Nadležan je' and 'sudi' bind: the trial is lawful only before the court named.
* Čl. 80 st. 3 of the courts law exempts only 'posebnih nadležnosti Vrhovnog suda' from its priority clause, which is not
  this case.
* Čl. 2 st. 3 of the juvenile law says a juvenile was 16 to 18 at the time of the offence, čl. 3 st. 1 counts those of 14
  to 16 too. The wider range is encoded; the witness was 17 and falls under both.

**After the comparison** (the first module was opened once this one was committed): added `settled_if_art11`. Čl. 11 of the
juvenile law can be read as a priority clause that reaches the courts law. Of two such clauses only the later counts
(`docs/method/conflicts.md`, "Two laws that each claim priority"), and then the pair is settled for the juvenile law.
`conflict_art11` is the control with both clauses at full strength. The text leaves the reading of čl. 11 open, so the
finding stays a candidate.
-/

namespace BihLaw.Findings.Bih2285CrossCheck

/-- The first-instance trial of a person for a criminal offence under FBiH law. -/
structure Trial where
  /-- Age 'u vrijeme izvršenja krivičnog djela' (juvenile law čl. 2 and 3). -/
  ageAtOffence : Nat
  /-- Age when the proceedings start and at trial (čl. 14, čl. 72 st. 1). -/
  ageAtTrial : Nat
  /-- 'učestvovao u izvršenju krivičnog djela zajedno sa punoljetnom osobom' (čl. 79 st. 1). -/
  withAdult : Bool
  /-- 'nakon okončanog pripremnog postupka' (čl. 79 st. 2). -/
  preparatoryEnded : Bool
  /-- 'na obrazložen prijedlog tužitelja' (čl. 79 st. 2). -/
  reasonedProposal : Bool
  /-- 'O spajanju postupka odlučuje sudija za maloljetnike' (čl. 79 st. 2): that judge joined the proceedings. -/
  joinedByJuvenileJudge : Bool
  /-- 'može odlučiti da se … postupak razdvoji' (čl. 79 st. 4): they were separated again. -/
  separatedAgain : Bool

/-- The kinds of court of the Federation (courts law čl. 1). The conduct is which of them tries at first instance. -/
inductive Court where
  | municipal
  | cantonal
  | supreme
  deriving DecidableEq

def courtsAct : String := "Zakon o sudovima u Federaciji Bosne i Hercegovine"

def juvenileAct : String := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"

def courtsSrc : Source where
  jurisdiction := .fbih
  rank := .law
  act := courtsAct
  gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21"
  article := "čl. 27 tač. 1"

def juvenileSrc (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := juvenileAct
  gazette := "Službene novine Federacije BiH 7/14, 74/20"
  article := article

/-- 'samo ako je spajanje postupka neophodno za svestrano razrješenje stvari' (juvenile law čl. 79 st. 2). -/
def necessary : OpenTerm Trial where
  term := "neophodno za svestrano razrješenje stvari"
  source := juvenileSrc "čl. 79 st. 2"
  decidedBy := "the juvenile judge (sudija za maloljetnike), without appeal (čl. 79 st. 5)"
  why := "whether joining is needed to resolve the matter fully is a judgement on the facts of the case"

/-- Criminal proceedings against a juvenile: 14 to 18 at the time of the offence (juvenile law čl. 2 st. 3, čl. 3), not yet
23 when tried (čl. 14 'prestaje sa navršenom 23 godinom života', čl. 72 st. 1). -/
def AgainstJuvenile (t : Trial) : Prop :=
  14 ≤ t.ageAtOffence ∧ t.ageAtOffence < 18 ∧ t.ageAtTrial < 23

/-- The case of čl. 79 st. 2 of the juvenile law: joined with the adult's proceedings on all its conditions, and not
separated again under st. 4. -/
def Joined (t : Trial) : Prop :=
  t.withAdult = true ∧ t.preparatoryEnded = true ∧ t.reasonedProposal = true ∧
    t.joinedByJuvenileJudge = true ∧ t.separatedAgain = false ∧ necessary.Holds t

/-- Courts law čl. 27 tač. 1 a): 'Općinski sud je nadležan: 1) U krivičnim predmetima: a) da u prvom stepenu sudi: … u svim
krivičnim postupcima protiv maloljetnika'. In force from 12. 7. 2005 (čl. 81). Čl. 80 st. 2: 'U slučaju da je ovaj Zakon u
suprotnosti sa drugim zakonima u Federaciji primjenjivat će se ovaj Zakon.' -/
def municipalTries : Norm Trial Court where
  source := courtsSrc
  enacted := 20050712
  scope := AgainstJuvenile
  overrides := fun src => src.act ≠ courtsAct
  deontic := .duty fun _ c => c = .municipal

/-- Juvenile law čl. 15 st. 2: 'Sud drugog stepena … u slučajevima iz člana 79. stav (2) ovog zakona sudi u prvom stepenu.'
In force from 6. 2. 2014, applied a year later (čl. 202). `over` is what čl. 11 is read to say on priority ('… i drugi
opći propisi, primjenjuju se ako ovim zakonom nije drugačije propisano'): nothing, or priority over the courts law. -/
def secondInstanceTries (over : Source → Prop) : Norm Trial Court where
  source := juvenileSrc "čl. 15 st. 2, čl. 79 st. 2"
  enacted := 20140206
  scope t := AgainstJuvenile t ∧ Joined t
  overrides := over
  deontic := .duty fun _ c => c = .cantonal

/-- The courts law prevails by its express clause. -/
theorem courts_express (over : Source → Prop) :
    PrevailsBy .express municipalTries (secondInstanceTries over) :=
  Or.inr ⟨(by decide : juvenileAct ≠ courtsAct), rfl, rfl⟩

/-- The juvenile law prevails as the later one. -/
theorem juvenile_posterior (over : Source → Prop) :
    PrevailsBy .posterior (secondInstanceTries over) municipalTries :=
  ⟨rfl, rfl, (by decide : juvenileAct ≠ courtsAct), (by decide : 0 < 20050712),
    (by decide : 20050712 < 20140206)⟩

/-- An ordinary, separated case: under čl. 27 only. -/
def separate : Trial :=
  { ageAtOffence := 17, ageAtTrial := 17, withAdult := false, preparatoryEnded := true, reasonedProposal := false,
    joinedByJuvenileJudge := false, separatedAgain := false }

/-- The juvenile law also prevails as the special one: joined cases are some of the cases against juveniles. So the result
does not depend on which act counts as later (čl. 80 of the courts law was amended by 52/14, after the juvenile law). -/
theorem juvenile_specialis (over : Source → Prop) :
    PrevailsBy .specialis (secondInstanceTries over) municipalTries :=
  ⟨rfl, rfl, fun _ h => h.1, separate, (by decide : 14 ≤ 17 ∧ 17 < 18 ∧ 17 < 23),
    fun h => Bool.noConfusion h.2.1⟩

/-- In every joined case the two laws name different courts, and the priority rules point in opposite directions. -/
theorem collision (over : Source → Prop) (t : Trial) (hj : AgainstJuvenile t) (h : Joined t) :
    GenuineConflictAt municipalTries (secondInstanceTries over) t :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hj, Norm.applies_of_no_exceptions rfl ⟨hj, h⟩,
    fun _ hc => Court.noConfusion (hc.1.symm.trans hc.2)⟩,
   fun hs => hs.2 .specialis (juvenile_specialis over),
   fun hs => hs.2 .express (courts_express over)⟩

/-- A person of 17 who committed the offence with an adult; joined on the prosecutor's reasoned proposal. -/
def robbery : Trial :=
  { ageAtOffence := 17, ageAtTrial := 17, withAdult := true, preparatoryEnded := true, reasonedProposal := true,
    joinedByJuvenileJudge := true, separatedAgain := false }

/-- Witness: `robbery`. The preparatory procedure is over and the juvenile judge has joined the case with the adult's. By the
courts law the municipal court tries it at first instance, by the juvenile law the cantonal court. The courts law has the
express clause, the juvenile law is later and special, so nothing settles it. It rests on the joining being 'neophodno
za svestrano razrješenje stvari'. -/
theorem conflict (h : Determined [necessary] robbery) :
    GenuineConflict municipalTries (secondInstanceTries fun _ => False) :=
  ⟨robbery, collision _ robbery (by decide : 14 ≤ 17 ∧ 17 < 18 ∧ 17 < 23)
    ⟨rfl, rfl, rfl, rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩⟩

/-- Control: čl. 11 of the juvenile law read as a priority clause over the courts law, and both clauses at full strength. -/
theorem conflict_art11 (h : Determined [necessary] robbery) :
    GenuineConflict municipalTries (secondInstanceTries fun src => src.act = courtsAct) :=
  ⟨robbery, collision _ robbery (by decide : 14 ≤ 17 ∧ 17 < 18 ∧ 17 < 23)
    ⟨rfl, rfl, rfl, rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩⟩

/-- Čl. 11 read as a priority clause over the courts law: it is the later clause, so the earlier one of the courts law does
not count against the juvenile law, and every rule points to the juvenile law. -/
theorem settled_if_art11 :
    Settled (secondInstanceTries fun src => src.act = courtsAct)
      { municipalTries with overrides := fun src => src.act ≠ courtsAct ∧ src.act ≠ juvenileAct } := by
  refine ⟨⟨.express, rfl, Or.inr ⟨rfl, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 separate (by decide : 14 ≤ 17 ∧ 17 < 18 ∧ 17 < 23)).2.1
  | posterior => exact absurd hp.2.2.2.2 (by decide : ¬ 20140206 < 20050712)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1.2 rfl
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide : ¬ Rank.law.Above .law)
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih2285CrossCheck
