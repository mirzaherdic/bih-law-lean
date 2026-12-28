import BihLaw.Defeasible

/-!
# BIH-2796, cross-check (MH-2721)

Second formalization, written without reading `BihLaw.Findings.Bih2796` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`. (`docs/method/conflicts--fines-and-penalties.md`, which every
cross-check of a fine reads, already says how this pair is treated: two open terms, a control, and a candidate in the end.)

**TK Zakon o javnom redu i miru** (9/01, 11/01, 11/07, 14/11, 5/21) čl. 3 st. 2: "Prekršioce javnog reda i mira iz člana 3. stav 1. tački 1., 2. i 3.
koji su zatečeni na licu mjesta ili naknadno pronađene, ovlašteni službenici organa Ministarstva unutrašnjih poslova mogu privesti dežurnom
sudiji nadležnog općinskog suda radi vođenja prekršajnog postupka protiv istih." Items 1 to 3: quarrels, shouting and insolent conduct; fights,
abuse and attacks; especially insolent conduct, all in a public place.

**FBiH Zakon o prekršajima** (ZP; 63/14, 19/25).

* čl. 17 st. 1: "Policijski službenik može na zahtjev ovlaštene službene osobe lišiti slobode osobu koja je osumnjičena za prekršaj, ali je dužna
  takvu osobu odmah, a najkasnije u roku 12 sati, izvesti pred sud kako bi se osiguralo njeno prisustvo u sudu pod sljedećim uvjetima: 1) kada
  osoba odbija ili nije u mogućnosti otkriti svoj identitet, 2) kada osoba nije nastanjena u Bosni i Hercegovini ili privremeno boravi u
  inozemstvu, a postoji sumnja da može pobjeći kako bi izbjegla odgovornost za prekršaj ili 3) kada postoji opasnost da će osoba nastaviti sa
  vršenjem prekršaja, ili ponovo počiniti istovrsni prekršaj."
* čl. 17 st. 3: "Svako lišenje slobode može biti određeno samo ako se ista svrha ne može ostvariti drugom mjerom, mora biti razumno i u skladu s
  prirodom počinjenog prekršaja, …"
* čl. 113 st. 2: "U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon."

**Readings.**

* *'Privesti' is depriving of liberty*: the police take the person to the judge whether they will or not. A person who comes along freely is not
  modelled.
* *Čl. 17 as a limit.* It is worded as a power, but 'pod sljedećim uvjetima' and st. 3 ('Svako … samo ako') leave no other deprivation of liberty
  on suspicion of a misdemeanour. The 12 hours and the request of an authorised officer are met in the witness.
* *Open terms*: the danger of a new offence (tač. 3), the suspicion of flight (tač. 2), and whether another measure would do (st. 3). The witness
  has a known identity and lives in BiH, so tač. 1 and 2 are out as facts; the theorem needs that the danger is not there **or** that another
  measure would do.
* *The cantonal power as written* names no such condition. Whether it is meant to be used only within čl. 17 the law does not say; it has no
  reference to the ZP. `no_conflict_if_within_art17` proves that nothing collides on that reading. This stays open.
* *Priority*: two legal orders, no clause of the cantonal law giving way; čl. 113 st. 2 names the norm to apply and does not settle the pair.
-/

namespace BihLaw.Findings.Bih2796CrossCheck

open BihLaw

/-- A person suspected of a misdemeanour, facing the police. -/
structure Suspect where
  /-- the item of čl. 3 st. 1 of the cantonal law they are suspected of; 0 for another misdemeanour -/
  item : Nat
  /-- 'na javnom mjestu' (or a place čl. 4 equates with it) -/
  publicPlace : Bool
  /-- 'zatečeni na licu mjesta' -/
  caughtAtScene : Bool
  /-- 'naknadno pronađene' -/
  foundLater : Bool
  /-- 'odbija ili nije u mogućnosti otkriti svoj identitet' -/
  identityWithheld : Bool
  /-- 'nije nastanjena u Bosni i Hercegovini ili privremeno boravi u inozemstvu' -/
  notResident : Bool
  /-- an authorised officer asked for it ('na zahtjev ovlaštene službene osobe') -/
  requested : Bool
  deriving DecidableEq, Repr

/-- What the police do. -/
inductive Action where
  | letGo
  /-- deprive of liberty and bring before the judge within so many hours -/
  | bring (hours : Nat)
  deriving DecidableEq, Repr

def zp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

def flight : OpenTerm Suspect :=
  { term := "postoji sumnja da može pobjeći kako bi izbjegla odgovornost za prekršaj"
    source := zp "čl. 17 st. 1 tač. 2"
    decidedBy := "the police, then the court"
    why := "a suspicion assessed from the circumstances" }

def danger : OpenTerm Suspect :=
  { term := "postoji opasnost da će osoba nastaviti sa vršenjem prekršaja, ili ponovo počiniti istovrsni prekršaj"
    source := zp "čl. 17 st. 1 tač. 3"
    decidedBy := "the police, then the court"
    why := "a forecast about the person" }

def necessary : OpenTerm Suspect :=
  { term := "samo ako se ista svrha ne može ostvariti drugom mjerom"
    source := zp "čl. 17 st. 3"
    decidedBy := "the police, then the court"
    why := "whether a milder measure would do depends on the case" }

/-- One of the three grounds of čl. 17 st. 1. -/
def Ground (s : Suspect) : Prop :=
  s.identityWithheld = true ∨ (s.notResident = true ∧ flight.Holds s) ∨ danger.Holds s

/-- What čl. 17 st. 1 and 3 allow. -/
def Lawful17 (s : Suspect) (a : Action) : Prop :=
  ∀ h, a = .bring h → Ground s ∧ necessary.Holds s ∧ s.requested = true ∧ h ≤ 12

/-- TK čl. 3 st. 2: an offender of tač. 1 to 3 in a public place, caught at the scene or found later. The police may bring them before the
judge, or not. -/
def mayBring : Norm Suspect Action :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom redu i miru"
        gazette := "Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21", article := "čl. 3 st. 2" }
    enacted := 20010814
    scope := fun s => (s.item = 1 ∨ s.item = 2 ∨ s.item = 3) ∧ s.publicPlace = true ∧
      (s.caughtAtScene = true ∨ s.foundLater = true)
    deontic := .permission fun _ _ => True }

/-- ZP čl. 17 st. 1 and 3: whoever is suspected of a misdemeanour is deprived of liberty only on a ground, where nothing milder will do, on
request, and for 12 hours at most. -/
def onlyUnderArt17 : Norm Suspect Action :=
  { source := zp "čl. 17 st. 1; čl. 17 st. 3; čl. 113 st. 2"
    enacted := 20140814
    scope := fun _ => True
    deontic := .duty Lawful17 }

/-- Someone who shouted in a street café yesterday and is found at home today: they show their identity card and live in Tuzla. -/
def witness : Suspect :=
  { item := 1, publicPlace := true, caughtAtScene := false, foundLater := true, identityWithheld := false, notResident := false
    requested := true }

theorem unsettled : ¬ Settled mayBring onlyUnderArt17 ∧ ¬ Settled onlyUnderArt17 mayBring :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- If there is no danger of a new offence, or a milder measure (a summons) would do, the cantonal law lets the police bring this person before
the judge and the ZP does not. -/
theorem conflict (h : ¬ danger.Holds witness ∨ ¬ necessary.Holds witness) : GenuineConflict mayBring onlyUnderArt17 := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, Or.inr rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    .bring 2, trivial, ?_⟩, unsettled⟩
  intro hl
  obtain ⟨hg, hn, _⟩ := hl 2 rfl
  rcases h with h | h
  · rcases hg with hg | ⟨hg, _⟩ | hg
    · exact Bool.noConfusion hg
    · exact Bool.noConfusion hg
    · exact h hg
  · exact h hn

/-- The other reading: the cantonal power is to be used within čl. 17. -/
def mayBringWithin17 : Norm Suspect Action :=
  { mayBring with deontic := .permission Lawful17 }

/-- On that reading nothing collides, in any case. -/
theorem no_conflict_if_within_art17 : ¬ GenuineConflict mayBringWithin17 onlyUnderArt17 :=
  fun ⟨_, ⟨_, _, _, h1, h2⟩, _⟩ => h2 h1

end BihLaw.Findings.Bih2796CrossCheck
