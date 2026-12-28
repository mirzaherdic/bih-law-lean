import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2796: bringing a person who disturbed the peace before the duty judge (TK Zakon o javnom redu i miru čl. 3 st. 2) vs the conditions for depriving a suspect of a misdemeanour of liberty (FBiH Zakon o prekršajima čl. 17 st. 1, 3)

Formalized in MH-2003.

**The cantonal law** ("TK"): Zakon o javnom redu i miru, Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21 (amendments applied in `corpus/`).
* čl. 3 st. 2: 'Prekršioce javnog reda i mira iz člana 3. stav 1. tački 1., 2. i 3. koji su zatečeni na licu mjesta ili naknadno pronađene, ovlašteni
  službenici organa Ministarstva unutrašnjih poslova mogu privesti dežurnom sudiji nadležnog općinskog suda radi vođenja prekršajnog postupka protiv
  istih.' It stood in the law of 2001 (in force 14. 8. 2001); 5/21 only took out 'za prekršaje'.
* Items 1 to 3 of čl. 3 st. 1: quarrel, shouting or insolent conduct; a fight, abuse or attack; especially insolent conduct, all in a public place.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 left čl. 17 and 113 alone).
* čl. 17 st. 1: 'Policijski službenik može na zahtjev ovlaštene službene osobe lišiti slobode osobu koja je osumnjičena za prekršaj, ali je dužna takvu
  osobu odmah, a najkasnije u roku 12 sati, izvesti pred sud kako bi se osiguralo njeno prisustvo u sudu pod sljedećim uvjetima: 1) kada osoba odbija
  ili nije u mogućnosti otkriti svoj identitet, 2) kada osoba nije nastanjena u Bosni i Hercegovini ili privremeno boravi u inozemstvu, a postoji
  sumnja da može pobjeći kako bi izbjegla odgovornost za prekršaj ili 3) kada postoji opasnost da će osoba nastaviti sa vršenjem prekršaja, ili ponovo
  počiniti istovrsni prekršaj.'
* čl. 17 st. 3: 'Svako lišenje slobode može biti određeno samo ako se ista svrha ne može ostvariti drugom mjerom …'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**Readings.**
* 'Privesti' is a deprivation of liberty: the person is taken to the judge and may not leave. Čl. 17 st. 1 describes the same act ('lišiti slobode …
  izvesti pred sud').
* Čl. 17 is a limit, not one power among others: it names the conditions ('pod sljedećim uvjetima'), and st. 3 covers every deprivation of liberty
  ('Svako … samo ako').
* **The cantonal power is read as written**: it gives its own conditions (three offences; caught at the scene or found later) and names no other, nor
  the ZP. The other reading is open: a power ('mogu') silent on further conditions can be used only within čl. 17, and then nothing collides
  (`no_conflict_if_limited`). No words of either law decide between the two; see the finding's `explanation`.

**The open terms.** Whether there is a danger of a new offence, and whether a milder measure serves, is for the police and then the court. The
theorem needs that **one** of them is answered for the person; if both are answered against them, nothing collides (`no_collision_if_grounds`).

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect in
the framework only within one order; a cantonal law contrary to the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).
-/

namespace BihLaw.Findings.Bih2796

/-- A person the police of the canton deal with for a misdemeanour. -/
structure Suspect where
  /-- The item of TK čl. 3 st. 1; 0 for another misdemeanour. -/
  item : Nat
  /-- 'zatečeni na licu mjesta'. -/
  caughtAtScene : Bool
  /-- 'naknadno pronađene'. -/
  foundLater : Bool
  /-- 'na zahtjev ovlaštene službene osobe' (ZP čl. 17 st. 1). -/
  requested : Bool
  /-- 'odbija ili nije u mogućnosti otkriti svoj identitet'. -/
  identityWithheld : Bool
  /-- 'nije nastanjena u Bosni i Hercegovini ili privremeno boravi u inozemstvu'. -/
  livesAbroad : Bool
  deriving Repr

/-- What the police do. -/
inductive Action where
  /-- They take the person before the judge against their will. -/
  | bring
  /-- They leave the person at liberty: a misdemeanour order, a request to the court, a summons. -/
  | leaveFree
  deriving Repr, DecidableEq

def cantonalSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21", article := "čl. 3 st. 2" }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

/-- The suspicion of flight. -/
def flight : OpenTerm Suspect :=
  { term := "postoji sumnja da može pobjeći kako bi izbjegla odgovornost za prekršaj"
    source := federalSource "čl. 17 st. 1 tač. 2"
    decidedBy := "the police officer, then the court"
    why := "the law gives no criteria for the suspicion" }

/-- The danger of a further offence. -/
def danger : OpenTerm Suspect :=
  { term := "postoji opasnost da će osoba nastaviti sa vršenjem prekršaja, ili ponovo počiniti istovrsni prekršaj"
    source := federalSource "čl. 17 st. 1 tač. 3"
    decidedBy := "the police officer, then the court"
    why := "a forecast about the person, for which the law gives no criteria" }

/-- No milder measure serves the purpose. -/
def necessary : OpenTerm Suspect :=
  { term := "ako se ista svrha ne može ostvariti drugom mjerom"
    source := federalSource "čl. 17 st. 3"
    decidedBy := "the police officer, then the court"
    why := "whether another measure is enough depends on the case; the law lists none" }

/-- The three grounds of ZP čl. 17 st. 1. -/
def Ground (s : Suspect) : Prop :=
  s.identityWithheld = true ∨ (s.livesAbroad = true ∧ flight.Holds s) ∨ danger.Holds s

/-- What ZP čl. 17 st. 1 and 3 ask before a suspect is deprived of liberty. -/
def FederalConditions (s : Suspect) : Prop := s.requested = true ∧ Ground s ∧ necessary.Holds s

/-- The conditions of TK čl. 3 st. 2: an offence of items 1 to 3, the person caught at the scene or found later. -/
def CantonalConditions (s : Suspect) : Prop :=
  (s.item = 1 ∨ s.item = 2 ∨ s.item = 3) ∧ (s.caughtAtScene = true ∨ s.foundLater = true)

/-- TK čl. 3 st. 2 (quoted above), as written. Allowed: to bring the person before the judge, or not ('mogu'). -/
def mayBring : Norm Suspect Action :=
  { source := cantonalSource
    enacted := 20010814
    scope := CantonalConditions
    deontic := .permission fun _ _ => True }

/-- ZP čl. 17 st. 1 and 3 (quoted above). Condition: a suspect of a misdemeanour, which every situation here is. Compliant: the person is brought
before the court only when the conditions are met. -/
def limit : Norm Suspect Action :=
  { source := federalSource "čl. 17 st. 1, 3"
    enacted := 20140814
    scope := fun _ => True
    overrides := fun src => src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun s a => a = .bring → FederalConditions s }

/-- A resident with an identity card who took part in a shouting match (item 1) and is found at home two days later. The request of an authorised
official is there, so nothing turns on it. -/
def resident : Suspect :=
  { item := 1, caughtAtScene := false, foundLater := true, requested := true, identityWithheld := false, livesAbroad := false }

/-- For the resident the only ground left is the danger of a new offence. -/
theorem ground_iff : Ground resident ↔ danger.Holds resident := by
  constructor
  · intro h
    rcases h with h | h | h
    · exact absurd h (by decide)
    · exact absurd h.1 (by decide)
    · exact h
  · exact fun h => Or.inr (Or.inr h)

/-- The witness in words: the police find at home, two days after a shouting match, a resident whose identity they know, and take them before the duty
judge. TK čl. 3 st. 2 allows it. If there is no danger of a new offence, or a summons would do, ZP čl. 17 forbids it. -/
theorem conflict (h : ¬ danger.Holds resident ∨ ¬ necessary.Holds resident) : GenuineConflict mayBring limit :=
  ⟨resident,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, Or.inr rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
      .bring, trivial, fun hc => h.elim (fun hd => hd (ground_iff.1 (hc rfl).2.1)) (fun hn => hn (hc rfl).2.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Controls -/

/-- Where the federal conditions are met, nothing collides. -/
theorem no_collision_if_grounds (s : Suspect) (h : FederalConditions s) : ¬ Collide mayBring limit s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- The other reading: a bare power, to be used only within ZP čl. 17. -/
def mayBringWithin : Norm Suspect Action :=
  { mayBring with deontic := .permission fun s a => a = .bring → FederalConditions s }

/-- On that reading the two laws never collide. -/
theorem no_conflict_if_limited : ¬ GenuineConflict mayBringWithin limit :=
  fun ⟨_, ⟨_, _, _, ha, hn⟩, _⟩ => hn ha

end BihLaw.Findings.Bih2796
