import BihLaw.Findings.Bih2674

/-!
# BIH-2689: Head of a secondary school in Bosansko-podrinjski kanton Goražde prosecuted for a listed offence punishable by up to five years: must be suspended at once when proceedings start (Закон о средњем образовању и одгоју čl. 144 st. 1) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-1951, on the model of BIH-2146. Cantonal acts: Закон о средњем образовању и одгоју (Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP",
Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 144 st. 1: 'Ако се покрене поступак против директора за кривична дјела из члана 117. став (1), овог Закона или се налази у притвору или је затечен у извршењу кривичног дјела за које се може изрећи казна
  затвора у трајању од најмање пет година, школски одбор је обавезан одмах да суспендира директора школе.'
* čl. 117 st. 1: unfit is a person 'које је правоснажном пресудом осуђено на казну затвора за кривично дјело против уставног поретка, против живота и тијела, …'.
* čl. 144 st. 2: the suspended head receives the full pay. St. 3: an acting head is appointed 'до окончања поступка, али не дуже од шест мјесеци'.

**Is the measure a 'posljedica pokretanja postupka'?** Yes, as decided for BIH-2146, 2147 and 2148: it follows from the state of the proceedings alone, without weighing the interest of the
school. On the reading **not** taken, a measure of the employer outside čl. 19, nothing collides (`Bih2674.no_conflict_if_employer_measure`, for every cantonal norm).

**Full pay.** The pay is kept, so only the work in the post is limited. That is read as a 'ograničenje određenih prava' (`isLimitation`), as for BIH-2677; it is weaker than for BIH-2146. Without it nothing collides
(`Bih2674.no_conflict_if_no_right_limited`).

**'Поступак'** is read as the criminal proceedings, since it is started 'за кривична дјела'. The offences 'из члана 117. став (1)' are read as the kinds of offence listed there, not as the final prison
sentence: with a final sentence there would be no proceedings to start.

**When the suspension begins** (cross-check, MH-2363). Čl. 19 gives the first day for rules that only tie a consequence to the start of the proceedings; read so, nothing would collide. That reading is not
open here: the board must suspend 'одмах' when the proceedings start, so čl. 144 sets the day itself.

**The three alternatives.** Only the first is claimed. Detention is left to the ZKP. A head caught in an offence punishable by at least five years is suspended for that fact and not for the proceedings; this
counts as another ground (`Ground`), in favour of no conflict. The witness was not caught in the act.

**Other grounds.** Čl. 117a st. 2 lets a school worker be suspended during disciplinary proceedings for a grave breach of duty. If it reaches the head, a suspension on it honours both laws (`Bih2674.no_collision_with_other_ground`); the witness has none.

**Shared parts.** The person, the measure, the norm of ZKP čl. 19 (quoted there), its exception for detention and court bans, the lemmas and the controls on heavier offences and on detention
are in `BihLaw/Findings/Bih2674.lean`.

**Priority.** Two legal orders and no clause of either act on the other: neither the later nor the more special law settles the pair.
-/

namespace BihLaw.Findings.Bih2689

open BihLaw Bih2674

def bpk (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25", article }

/-- Caught in committing an offence for which prison of at least five years can be imposed. -/
def Caught (s : Person) : Prop := s.caughtInAct = true ∧ 60 ≤ s.maxPrisonMonths

/-- Čl. 144 st. 1 (quoted above). Conditions: the head; proceedings are started, and not yet ended, for an offence of the list, or detention, or `Caught`. -/
def HeadCase (s : Person) : Prop :=
  s.post = .head ∧ ((s.started = true ∧ s.listedOffence = true) ∨ s.detained = true ∨ Caught s)

/-- What else than the proceedings justifies the suspension. -/
def Ground (s : Person) : Prop := s.otherGround = true ∨ Caught s

/-- The witness in words: the indictment of the head of a secondary school in the canton for a grave bodily injury, punishable by six months to five years, is confirmed. The head was not caught in the act;
there is no detention, no ban by the court, no judgment and no other ground of suspension. The school board is obliged to suspend the head at once; under ZKP čl. 19 such a consequence begins only on the day of the
convicting judgment. -/
theorem conflict : GenuineConflict (order (bpk "čl. 144 st. 1") HeadCase Ground) (notBefore True True) :=
  ⟨injury .head, collision ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩ rfl rfl rfl (fun h => h.elim Bool.false_ne_true fun h => Bool.false_ne_true h.1),
    unsettled rfl _ _ True True⟩

/-- A head caught in the act of such an offence: a suspension for that fact is counted as honouring both laws. -/
theorem no_collision_if_caught (src : Source) (s : Person) (h : Caught s) : ¬ Collide (order src HeadCase Ground) (notBefore True True) s :=
  no_collision_with_other_ground src _ _ s (Or.inr h)

end BihLaw.Findings.Bih2689
