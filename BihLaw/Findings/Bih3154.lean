import BihLaw.Defeasible

/-!
# BIH-3154: proof of settled taxes from the bodies of Republika Srpska: the foreigner must obtain it (RS evidence rulebook 86/14 čl. 5) vs the body obtains data from official records ex officio (Закон о општем управном поступку čl. 124 st. 3)

Formalized in MH-2175 after its parallels BIH-1845 and BIH-2354. Правилник о начину прибављања доказа … (Službeni glasnik Republike Srpske 86/14, in force
7. 10. 2014); Закон о општем управном поступку (ZUP; 13/02 with 87/07, 50/10 and 66/18).

* Rulebook čl. 5: 'Доказ о измирењу свих пореских и других финансијских обавеза странац прибавља од надлежног пореског или другог надлежног органа у земљи
  поријекла странца и у Босни и Херцеговини.' Čl. 2, on security, residence and expulsion: the proofs 'прибављају се по службеној дужности'. The rulebook
  knows both ways and puts this proof on the foreigner.
* ZUP čl. 124 st. 3: 'Службено лице прибавиће по службеној дужности податке о чињеницама о којима се води службена евиденција.' Čl. 125 st. 2: 'Од странке се
  неће тражити да поднесе доказе, које брже и лакше може прибавити орган'.
* RS tax procedure law (78/20) čl. 12 st. 1 tač. 11 and 16: the Tax Administration keeps the tax records and issues certificates 'o podacima o kojima vodi
  službenu evidenciju'; čl. 4 st. 3 tač. 1: it must give the data to 'republičkim organima uprave', so to the ministry that decides.

**They collide**, on the reading of 'по службеној дужности' taken in BIH-1845: a body that makes the applicant bring the proof has not taken the burden on
itself, and čl. 125 st. 2 forbids asking for it. If the body may do both, nothing collides (`apart_if_both_may_be_done`).

**No special law.** ZUP čl. 2 lets questions of procedure be regulated otherwise only 'посебним законом', and čl. 3 applies the ZUP 'у свим оним питањима која нису
уређена посебним законом'. The RS citizenship law does not say who brings the proof. Its čl. 11 st. 3 has the minister issue the 'podzakonski akt kojim se
detaljnije reguliše pribavljanje dokaza'. That is closer to the question than the clause of BIH-1845 (on 'procedure'): it names the obtaining of proofs. But it
calls the act a bylaw and lets it regulate in more detail; it neither says that the foreigner brings the proofs nor that the rulebook may depart from the
ZUP. Were the rulebook lent the place of the special law, the pair would be settled (`settled_if_delegation_counts_as_law`). The ranks differ, so
*specialis* and *posterior* do not reach the pair.

**The state rulebook** on evidence (7/14 čl. 5) also has the foreigner obtain the proof 'u zemlji porijekla i u BiH'. It is a bylaw of another order and no
'посебан закон' either; the RS rulebook repeats its rule.

Modelling choices. A situation is one application on a ground that asks for settled taxes (RS citizenship law čl. 11 st. 1 tač. i), without the proof in
the file, and one debt or tax to be proved settled. Proof from the country of origin and data in records of bodies outside Republika Srpska are not claimed.
-/

namespace BihLaw.Findings.Bih3154

open BihLaw

/-- Who could confirm that the obligation is settled. -/
inductive Keeper where
  /-- the RS Tax Administration, from its official record -/
  | rsTaxAdministration
  /-- a body in the country of origin -/
  | countryOfOrigin
  /-- no official record is kept -/
  | noRecord
  deriving DecidableEq, Repr

structure Application where
  keeper : Keeper
  deriving DecidableEq, Repr

/-- What the ministry does about the missing proof. -/
structure Handling where
  requiresOfForeigner : Bool
  obtainsItself : Bool
  deriving DecidableEq, Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем",
    gazette := "Službeni glasnik Republike Srpske 86/14", article }

/-- Rulebook čl. 5 (quoted above). Condition encoded: settled taxes are to be proved (every situation). Compliant: the proof is required of the
foreigner. -/
def foreignerObtains : Norm Application Handling :=
  { source := rulebook "čl. 5"
    enacted := 20141007
    scope := fun _ => True
    deontic := .duty fun _ h => h.requiresOfForeigner = true }

/-- ZUP čl. 124 st. 3 with čl. 125 st. 2 (quoted above). Condition encoded: the fact is in an official record of Republika Srpska. Compliant: the ministry
obtains the data and does not put the proof on the party. `asLaw`: whether the rulebook counts as the special law of čl. 2 and 3. -/
def exOfficio (asLaw : Bool) : Norm Application Handling :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Закон о општем управном поступку",
        gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18", article := "čl. 124 st. 3" }
    scope := fun a => a.keeper = .rsTaxAdministration
    yields := fun src => asLaw = true ∧ src.act = (rulebook "").act
    deontic := .duty fun _ h => h.obtainsItself = true ∧ h.requiresOfForeigner = false }

/-- A foreigner with permanent residence and a shop in Banja Luka encloses no proof from the RS Tax Administration. -/
def witness : Application := ⟨.rsTaxAdministration⟩

/-- `witness`: the rulebook puts the proof on the foreigner; the procedure law has the ministry obtain it from the tax records. It cannot do both. -/
theorem conflict : GenuineConflict foreignerObtains (exOfficio false) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => Bool.noConfusion (h.2.2.symm.trans h.1)⟩,
    unsettled_of_rank_ne (by simp [foreignerObtains, exOfficio, rulebook]) (fun h => h) (fun h => Bool.noConfusion h.1)⟩

/-- The reading not taken: čl. 11 st. 3 of the citizenship law gives the rulebook the place of a special law. Then it prevails. -/
theorem settled_if_delegation_counts_as_law : Settled foreignerObtains (exOfficio true) := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by simp [SameRank, foreignerObtains, exOfficio, rulebook])
  | posterior => exact absurd hp.2.1 (by simp [SameRank, foreignerObtains, exOfficio, rulebook])
  | superior => exact hp.2 ⟨rfl, rfl⟩
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- ZUP čl. 124 st. 3 under a reading not taken: the ministry obtains the data, whatever it asks of the foreigner besides. -/
def exOfficioBeside : Norm Application Handling :=
  { exOfficio false with deontic := .duty fun _ h => h.obtainsItself = true }

theorem apart_if_both_may_be_done (a : Application) : ¬ Collide foreignerObtains exOfficioBeside a :=
  fun ⟨_, _, h⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

/-- Control: what is in no official record of Republika Srpska is for the foreigner to prove. -/
theorem apart_without_record (b : Bool) (a : Application) (h : a.keeper ≠ .rsTaxAdministration) :
    ¬ Collide foreignerObtains (exOfficio b) a :=
  fun ⟨_, hz, _⟩ => h hz.1

end BihLaw.Findings.Bih3154
