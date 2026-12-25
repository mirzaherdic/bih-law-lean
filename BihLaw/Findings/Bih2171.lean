import BihLaw.Defeasible

/-!
# BIH-2171 (rejected): objects taken though nobody is found guilty (Zakon o krivičnom postupku FBiH čl. 412 st. 1) against no criminal sanction without guilt (FBiH Krivični zakon čl. 4a, 6, 71)

Formalized in MH-1605. "KZ": Krivični zakon Federacije Bosne i Hercegovine, 36/03 to 58/25. "ZKP": Zakon o krivičnom postupku Federacije Bosne i
Hercegovine, 35/03 to 74/20.

* ZKP čl. 412 st. 1: 'Predmeti koji se po KZFBiH moraju oduzeti oduzet će se i kad se krivični postupak ne završi presudom kojom se optuženi proglašava
  krivim, ako to zahtijevaju interesi opće sigurnosti i interesi morala o čemu se donosi posebno rješenje.'
* KZ čl. 4a: 'Niko ne može biti kažnjen niti se prema njemu mogu izreći druge krivičnopravne sankcije, ako nije kriv za počinjeno krivično djelo.'
* KZ čl. 6 and 71 item e: security measures are criminal sanctions, and taking objects is one of them, imposed on 'učiniteljima krivičnih djela'.

**The order of čl. 412 is best read as no sanction imposed on the accused, and then nothing collides** (`no_collision_if_measure_on_object`). It is
not part of a judgment but a 'posebno rješenje'; it is served on the owner, and the owner has the appeal (st. 4, 5), not the accused; it rests on public
safety and morals, not on the act of the accused; and ZKP čl. 194 st. 3 and 4 tell the security measure imposed in a judgment from the decision
under čl. 412, to which the same rule applies only 'shodno'.

**If it is a sanction, čl. 4a is the later rule and prevails** (`settled`). Čl. 4a was inserted by 42/10 (čl. 2), published on 21 July 2010. Čl. 412 st. 1
is of 35/03 (1 August 2003), last worded by 9/09 (čl. 138), published on 11 February 2009; later acts did not touch it. *Lex specialis* does not point
back, because the conditions cross: čl. 412 also covers an accused who was guilty but died or can no longer be prosecuted, čl. 4a also cases without
objects. 'Kriv' is read as the KZ uses it: čl. 35 (sound mind, and intent or negligence), čl. 39 st. 1 ('Nije kriv počinitelj koji …').

**Control.** Only if the order were a sanction *and* 'nije kriv' meant everyone not found guilty by a judgment (ZKP čl. 3 st. 1) would čl. 412 be the
earlier special rule against a later general one, and the pair unsettled (`genuine_if_sanction_and_presumption`). The KZ's own use of 'kriv' and the
form of the order speak against both steps.
-/

namespace BihLaw.Findings.Bih2171

open BihLaw

/-- Criminal proceedings that have ended. -/
structure Ending where
  /-- a judgment finds the accused guilty -/
  foundGuilty : Bool
  /-- the accused is guilty in the sense of KZ čl. 35 and 39 -/
  guilty : Bool
  /-- there are objects that must be taken under the KZ (čl. 78) -/
  objects : Bool
  deriving DecidableEq, Repr

/-- Conduct: the court orders the objects taken. -/
abbrev Taken := Bool

def zkp : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article := "čl. 412 st. 1" }

/-- The public interest of čl. 412 st. 1. -/
def publicInterest : OpenTerm Ending :=
  { term := "ako to zahtijevaju interesi opće sigurnosti i interesi morala", source := zkp,
    decidedBy := "the judge or the panel, under review on the owner's appeal (čl. 412 st. 2, 5)",
    why := "the law gives no criteria" }

/-- ZKP čl. 412 st. 1 (quoted above). Conditions: no judgment of guilt, objects that must be taken under the KZ, the public interest. `d`: the day the
act that last worded it entered into force. -/
def takeObjects (d : Nat) : Norm Ending Taken :=
  { source := zkp
    enacted := d
    scope := fun e => e.foundGuilty = false ∧ e.objects = true ∧ publicInterest.Holds e
    deontic := .duty fun _ c => c = true }

/-- KZ čl. 4a (quoted above). `notGuilty`: the reading of 'nije kriv'; `sanction`: whether the order of ZKP čl. 412 is a criminal sanction imposed on
the accused. `d`: the day 42/10 entered into force. -/
def noSanction (notGuilty : Ending → Prop) (sanction : Prop) (d : Nat) : Norm Ending Taken :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
                article := "čl. 4a" }
    enacted := d
    scope := notGuilty
    deontic := .duty fun _ c => sanction → c = false }

/-- 'Nije kriv' as the KZ uses it. -/
def withoutGuilt (e : Ending) : Prop := e.guilty = false

/-- 'Nije kriv' as not found guilty by a judgment. -/
def notConvicted (e : Ending) : Prop := e.foundGuilty = false

/-- Acquitted because of an unavoidable mistake of fact (KZ čl. 39 st. 1); objects were used in the act. -/
def acquitted : Ending := { foundGuilty := false, guilty := false, objects := true }

/-- The accused was guilty but died before the judgment. -/
def deceased : Ending := { foundGuilty := false, guilty := true, objects := true }

/-- If the order is no sanction imposed on the accused, no situation has a collision, whatever 'kriv' means. -/
theorem no_collision_if_measure_on_object (g : Ending → Prop) (sanction : Prop) (h : ¬ sanction) (d a : Nat) (e : Ending) :
    ¬ Collide (takeObjects d) (noSanction g sanction a) e :=
  fun hc => hc.2.2 true ⟨rfl, fun hs => absurd hs h⟩

/-- If it is one, the two collide for the acquitted accused. -/
theorem collide_if_sanction (d a : Nat) (h : publicInterest.Holds acquitted) :
    Collide (takeObjects d) (noSanction withoutGuilt True a) acquitted :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans (hc.2 trivial))⟩

theorem acts_differ (g : Ending → Prop) (s : Prop) (d a : Nat) :
    (noSanction g s a).source.act ≠ (takeObjects d).source.act := by
  show "Krivični zakon Federacije Bosne i Hercegovine" ≠ "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
  decide

/-- Then čl. 4a prevails as the later rule. `hd`, `hlt`: čl. 412 st. 1 was in its present words before 42/10 was. `h`: the public interest can also
require the taking where the accused was guilty but died, so čl. 412 is not the narrower rule. -/
theorem settled (sanction : Prop) (d a : Nat) (hd : 0 < d) (hlt : d < a) (h : publicInterest.Holds deceased) :
    Settled (noSanction withoutGuilt sanction a) (takeObjects d) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, acts_differ _ _ d a, hd, hlt⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 deceased ⟨rfl, rfl, h⟩)
  | posterior => exact Nat.lt_asymm hlt hp.2.2.2.2
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | h | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact hp.elim id (fun h => h.1)

/-- The rejection: no genuine conflict, whether or not the order is a sanction. -/
theorem not_genuine (sanction : Prop) (d a : Nat) (hd : 0 < d) (hlt : d < a) (h : publicInterest.Holds deceased) :
    ¬ GenuineConflict (takeObjects d) (noSanction withoutGuilt sanction a) :=
  fun ⟨_, hg⟩ => not_genuine_of_settled (Or.inr (settled sanction d a hd hlt h)) hg

/-- Control: on the two readings the text speaks against, the earlier rule would be the special one and the conflict genuine. -/
theorem genuine_if_sanction_and_presumption (d a : Nat) (hd : 0 < d) (hlt : d < a) (h : publicInterest.Holds acquitted) :
    GenuineConflict (takeObjects d) (noSanction notConvicted True a) := by
  refine ⟨acquitted, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans (hc.2 trivial))⟩, ?_⟩
  exact unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ ht => ht.1, { foundGuilty := false, guilty := false, objects := false }, rfl,
      fun ht => Bool.noConfusion ht.2.1⟩
    ⟨rfl, rfl, acts_differ _ _ d a, hd, hlt⟩

end BihLaw.Findings.Bih2171
