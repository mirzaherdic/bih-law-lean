import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3828: recruiting a child for prostitution for gain: one to eight years and a fine (RS čl. 180 st. 1) vs five to twenty years as trafficking in children (čl. 146 st. 1)

Krivični zakonik Republike Srpske (64/17 to 78/26, composed from the gazettes in corpus/; no official consolidated text). Formalized in MH-2464.

Modelling choices.
* Bands: a range is read as in BIH-0096, a permission to impose any sentence within it and a duty to stay within it. Čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Prison is three months at the least (čl. 46 st. 1).
* Which is special: neither. Čl. 146 asks for no gain and covers every kind of exploitation; čl. 180 asks for gain, reaches who only should have known the age, and who
  only helps to run the services.
* The two doubts point opposite ways. If exploitation by prostitution is always for gain, čl. 146 is the narrower (`settled_if_always_for_gain`); not taken: čl. 146
  says nothing on gain, čl. 180 asks for it expressly. If čl. 180 is cut to those who recruit a child knowing its age, čl. 180 is the narrower
  (`settled_if_only_recruiters_compared`); not taken: the clause on the age is one condition on fault, and the acts are one list.
* Čl. 169 (anyone, six months to five years) gives way to čl. 180 for a child: `BihLaw.Findings.Bih3532`.
* The fine: čl. 180 orders it; under čl. 146 it may be added where the act is for gain (čl. 44 st. 5). So six years with a fine is within both bands
  (`six_years_and_fine_within_both`), and the collision is the ten years.
* Mitigation (čl. 53, 54) lowers floors only. Čl. 57 (continued offence) does not reach offences against sexual freedom (st. 2), and the witness is one act.
* One offence described twice, or two (čl. 56)? Read as one: the same act against the same child for the same end. The two articles stand in different chapters (freedoms
  and rights; sexual abuse of a child). The other reading: `no_collision_if_two`.
-/

namespace BihLaw.Findings.Bih3828

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23",
    article }

/-- What the offender knew of the victim's age. -/
inductive Age where
  /-- Knew it, or was aware of it as possible and agreed to it (intent, čl. 32). -/
  | intent
  /-- 'morao i mogao znati' (čl. 180 st. 1). -/
  | shouldHaveKnown
  | couldNotKnow

/-- One person's act against another. -/
structure Case where
  /-- The victim is under eighteen (čl. 123 st. 1 tač. 7). -/
  child : Bool
  age : Age
  /-- The offender recruits, transports, transfers, hands over, sells, buys, mediates in a sale, hides, keeps or accepts the victim (čl. 146 st. 1). -/
  recruits : Bool
  /-- The offender induces, incites or lures the victim to sexual services, enables handing it over for them, or takes part in organising or running
  them (čl. 180 st. 1). -/
  prostitutes : Bool
  /-- The act of čl. 146 is done for exploitation by prostitution. -/
  forProstitution : Bool
  /-- It is done for another exploitation of čl. 146 st. 1. -/
  otherExploitation : Bool
  /-- 'radi zarade ili druge koristi' (čl. 180 st. 1). -/
  gain : Bool
  /-- By force, threat, deceit or another means of čl. 146 st. 2. -/
  byCoercion : Bool
  /-- Against several persons (čl. 180 st. 3). -/
  severalVictims : Bool
  /-- In an organised criminal group (čl. 146 st. 5). -/
  inGroup : Bool
  /-- An official on duty (čl. 146 st. 6). -/
  official : Bool
  /-- Grievous injury, grave harm to health or death (čl. 146 st. 7). -/
  graveHarm : Bool

/-- Conduct: the sentence fixed for the act. -/
structure Sentence where
  /-- Prison, in months. -/
  months : Nat
  /-- A fine beside it. -/
  fine : Bool

/-- Čl. 146 st. 1: five to twenty years; a fine only where the act is for gain (čl. 44 st. 5). -/
def band146 (s : Case) (c : Sentence) : Prop := 60 ≤ c.months ∧ c.months ≤ 240 ∧ (c.fine = true → s.gain = true)

/-- Čl. 180 st. 1: one to eight years and a fine. -/
def band180 (c : Sentence) : Prop := 12 ≤ c.months ∧ c.months ≤ 96 ∧ c.fine = true

/-- The graver forms of trafficking in children, each with its own band. -/
def exceptions146 : List (Exception Case) :=
  [{ source := kzSource "čl. 146 st. 2", holds := fun s => s.byCoercion = true },
   { source := kzSource "čl. 146 st. 5", holds := fun s => s.inGroup = true },
   { source := kzSource "čl. 146 st. 6", holds := fun s => s.official = true },
   { source := kzSource "čl. 146 st. 7", holds := fun s => s.graveHarm = true }]

/-- Čl. 146 st. 1: 'Ko vrbuje, preveze, prebaci, preda, proda, kupi, posreduje u prodaji, sakriva, drži ili prihvati dijete radi iskorištavanja ili
eksploatacije njegovog rada, vršenja krivičnog djela, prostitucije ili drugih oblika seksualnog iskorištavanja, … kazniće se kaznom zatvora od pet do
dvadeset godina.' The child's consent does not matter (st. 8). Intent is
needed, also as to the age (čl. 35 st. 2: negligence only where the law punishes it). A fine may be added for an offence done for gain (čl. 44 st. 5: 'novčana kazna kao sporedna
kazna može se izreći i kad nije propisana zakonom'). Exceptions: the graver forms. -/
def trafficking : Norm Case Sentence :=
  { source := kzSource "čl. 146 st. 1"
    scope := fun s => s.child = true ∧ s.recruits = true ∧ s.age = .intent ∧ (s.forProstitution = true ∨ s.otherExploitation = true)
    exceptions := exceptions146
    deontic := .permission band146 }

/-- Čl. 180 st. 1: 'Ko, radi zarade ili druge koristi, dijete navodi, podstiče ili namamljuje na pružanje seksualnih usluga ili na drugi način omogući njegovu
predaju drugome radi pružanja seksualnih usluga, ili na bilo koji način učestvuje u organizovanju ili vođenju pružanja seksualnih usluga, a znao je ili je
morao i mogao znati da se radi o djetetu, kazniće se kaznom zatvora od jedne do osam godina i novčanom kaznom.' Exception: several persons (st. 3). -/
def procuring : Norm Case Sentence :=
  { source := kzSource "čl. 180 st. 1"
    scope := fun s => s.child = true ∧ s.gain = true ∧ s.prostitutes = true ∧ s.age ≠ .couldNotKnow
    exceptions := [{ source := kzSource "čl. 180 st. 3", holds := fun s => s.severalVictims = true }]
    deontic := .duty fun _ c => band180 c }

/-- Witness: someone without force or deceit recruits a girl of sixteen, whose age they know, for sexual services, to earn from them. -/
def witness : Case :=
  { child := true, age := .intent, recruits := true, prostitutes := true, forProstitution := true, otherExploitation := false, gain := true,
    byCoercion := false, severalVictims := false, inGroup := false, official := false, graveHarm := false }

/-- The same without gain, as a favour to an acquaintance: čl. 146 only. -/
def noGain : Case := { witness with gain := false }

/-- The same by someone who should have known the age but did not think of it: čl. 180 only. -/
def careless : Case := { witness with age := .shouldHaveKnown }

/-- Someone for a share of the money places the advertisements of a girl of sixteen who already sells sexual services, without recruiting or keeping her:
čl. 180 only. -/
def advertiser : Case := { witness with recruits := false, forProstitution := false }

theorem procuring_applies : procuring.applies witness :=
  ⟨⟨rfl, rfl, rfl, fun h => Age.noConfusion h⟩, fun e he => by
    simp only [procuring, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he; simp [witness]⟩

theorem not_excepted : ∀ e ∈ exceptions146, ¬ e.holds witness := by
  intro e he
  simp only [exceptions146, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl <;> simp [witness]

/-- The witness in words: someone recruits a girl of sixteen for sexual services to earn from them. That is recruiting a child for exploitation by
prostitution (čl. 146 st. 1), for which the court may impose ten years with a fine, and inducing a child to sexual services for gain (čl. 180 st. 1), for
which it may not go above eight. -/
theorem conflict : GenuineConflict trafficking procuring :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl, Or.inl rfl⟩, not_excepted⟩, procuring_applies,
      ⟨120, true⟩, ⟨by decide, by decide, fun _ => rfl⟩, fun h => absurd h.2.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noGain) ⟨rfl, rfl, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := careless) ⟨rfl, rfl, rfl, fun h => Age.noConfusion h⟩ (fun h => Age.noConfusion h.2.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Not every sentence breaks one of the two: six years with a fine is within both. So the pair is a permission conflict only. -/
theorem six_years_and_fine_within_both : band146 witness ⟨72, true⟩ ∧ band180 ⟨72, true⟩ :=
  ⟨⟨by decide, by decide, fun _ => rfl⟩, by decide, by decide, rfl⟩

/-! ## The other readings -/

/-- Čl. 146 st. 1, only its alternative of prostitution. -/
def childProstitution : Norm Case Sentence :=
  { trafficking with scope := fun s => s.child = true ∧ s.recruits = true ∧ s.age = .intent ∧ s.forProstitution = true }

/-- Compared on prostitution alone the conditions still cross. -/
theorem conflict_same_alternative : GenuineConflict childProstitution procuring :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl, rfl⟩, not_excepted⟩, procuring_applies,
      ⟨120, true⟩, ⟨by decide, by decide, fun _ => rfl⟩, fun h => absurd h.2.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noGain) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := advertiser) ⟨rfl, rfl, rfl, fun h => Age.noConfusion h⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 146, prostitution, if that exploitation were always for gain and always an act of čl. 180. -/
def childProstitutionForGain : Norm Case Sentence :=
  { trafficking with
    scope := fun s => s.recruits = true ∧ s.age = .intent ∧ s.child = true ∧ s.gain = true ∧ s.prostitutes = true ∧ s.forProstitution = true }

/-- Not taken: then čl. 146 would be the narrower rule and prevail. -/
theorem settled_if_always_for_gain : Settled childProstitutionForGain procuring :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2.1, h.2.2.2.1, h.2.2.2.2.1, fun h' => Age.noConfusion (h.2.1.symm.trans h')⟩,
      careless, ⟨rfl, rfl, rfl, fun h => Age.noConfusion h⟩, fun h => Age.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 180, only who intends the act against a child and recruits or keeps the child for it. -/
def procuringByRecruiter : Norm Case Sentence :=
  { procuring with
    scope := fun s => (s.child = true ∧ s.recruits = true ∧ s.age = .intent ∧ s.forProstitution = true) ∧ s.gain = true ∧ s.prostitutes = true }

/-- Not taken: were only those cases of čl. 180 compared, it would be the narrower rule by the gain, and prevail. -/
theorem settled_if_only_recruiters_compared : Settled procuringByRecruiter childProstitution :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, noGain, ⟨rfl, rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno
utvrditi kazne za svako od tih djela …'. -/

/-- A norm bounding only the sentence fixed for its own offence; `own` tells which of the two offences that is. -/
def ifTwo (own : Bool) (n : Norm Case Sentence) : Norm Case (Bool × Sentence) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .duty f => .duty fun s c => c.1 = own → f s c.2
      | .permission p => .permission fun s c => c.1 = own ∧ p s c.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true trafficking) (ifTwo false procuring) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3828
