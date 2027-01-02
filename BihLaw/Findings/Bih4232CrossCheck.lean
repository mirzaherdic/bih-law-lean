import BihLaw.Defeasible

/-!
# BIH-4232, cross-check (MH-3942)

Second formalization, written without reading `BihLaw.Findings.Bih4232` or the finding's explanation (`docs/method/cross-check.md`).
Written from the claim, `corpus/fbih/pravilnik-o-kucnom-redu-kazneno-popravnog-zavoda-poluotvorenog-tipa-sarajevo/` and
`corpus/fbih/zakon-o-izvrsenju-krivicnih-sankcija-u-federaciji-bosne-i-hercegovine/`.

* House rules čl. 51 st. 1: "Osuđene osobe imaju pravo da primaju pisma i pismene podneske od nadležnih organa i organizacija i da upućuju im
  podneske u cilju zaštite svojih prava i zakonom zaštićenih interesa." St. 2: "Pisma se zatvaraju i otvaraju u prisustvu osuđene osobe i vrši
  se samo kontrola sadržaja pisma (mogućnost slanja i primanja novca, droge i sl.) ali ne i sadržaj teksta u pismu."
* "Pisma" of st. 2 are the letters of st. 1, the only ones the article names, and st. 3 goes on with the submissions of st. 1.
* Law čl. 85 st. 1: "Osuđene osobe imaju pravo primati pismena od organa vlasti i drugih institucija i upućivati im podneske u svrhu zaštite
  svojih prava i zakonom zaštićenih interesa, bez ograničenja i kontrole." It forbids the prison every check. St. 2 of the house rules calls
  its own check "kontrola", so the word covers looking for money and drugs; `no_conflict_if_only_text` is the other reading.
* House rules čl. 101 st. 1 repeats the law ("bez ograničenja i kontrole"). On the same letters it contradicts čl. 51 st. 2 and does not remove
  it. If st. 2 were about all mail, čl. 101 would be the narrower rule of the same act and prevail (`settled_within_if_all_mail`).
* "Vrši se samo kontrola" orders the check and limits it. As a mere power it collides too (`conflict_if_power`).
* Conduct: what the prison does with the letter.
-/

namespace BihLaw.Findings.Bih4232CrossCheck

open BihLaw

/-- A letter that arrives for a prisoner of the prison in Sarajevo. -/
structure Letter where
  /-- it comes from a court, another authority or institution -/
  fromAuthority : Bool

/-- What the prison does with it. -/
structure Handling where
  openedBeforePrisoner : Bool
  /-- looked through for money, drugs and the like -/
  contentsChecked : Bool
  textRead : Bool

def houseRules : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo",
    gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024",
    article := "čl. 51 st. 2" }

def executionLaw : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24",
    article := "čl. 85 st. 1" }

/-- čl. 51 st. 2, on the letters of st. 1: opened before the prisoner, contents checked, text not read. -/
def check : Norm Letter Handling :=
  { source := houseRules,
    enacted := 20241004,
    scope := fun l => l.fromAuthority = true,
    deontic := .duty fun _ h => h.openedBeforePrisoner = true ∧ h.contentsChecked = true ∧ h.textRead = false }

/-- čl. 85 st. 1: no check of any kind. Opening alone is not counted as one. -/
def noCheck : Norm Letter Handling :=
  { source := executionLaw,
    enacted := 19981201,
    scope := fun l => l.fromAuthority = true,
    deontic := .duty fun _ h => h.contentsChecked = false ∧ h.textRead = false }

/-- A letter from a court. -/
def witness : Letter := ⟨true⟩

theorem collide : Collide check noCheck witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Bool.noConfusion (h.1.2.1.symm.trans h.2.1)⟩

/-- A court writes to a prisoner. The house rules have the letter opened and looked through for money and drugs; the law has it reach the
prisoner without control. No handling keeps both. The house rules are a bylaw and neither text gives way to the other: the conflict is
genuine. -/
theorem conflict : GenuineConflict check noCheck :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails noCheck check witness :=
  (superior_beats_posterior (a := noCheck) (b := check) rfl (by decide) (fun h => h) (fun h => h)
    collide.2.1 collide.1).2

/-! ## Controls -/

/-- st. 2 as a power to check. -/
def mayCheck : Norm Letter Handling :=
  { check with deontic := .permission fun _ h => h.openedBeforePrisoner = true ∧ h.textRead = false }

theorem conflict_if_power : GenuineConflict mayCheck noCheck :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ⟨true, true, false⟩, ⟨rfl, rfl⟩,
    fun h => Bool.noConfusion h.1⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law if "kontrola" meant only reading the text. -/
def noReading : Norm Letter Handling :=
  { noCheck with deontic := .duty fun _ h => h.textRead = false }

theorem no_conflict_if_only_text : ¬ GenuineConflict check noReading :=
  fun ⟨_, hg⟩ => hg.1.2.2 ⟨true, true, false⟩ ⟨⟨rfl, rfl, rfl⟩, rfl⟩

/-- st. 2 if it were about all mail. -/
def checkAllMail : Norm Letter Handling :=
  { check with scope := fun _ => True }

/-- čl. 101 st. 1 of the house rules: the law's rule in the same words. -/
def houseNoCheck : Norm Letter Handling :=
  { noCheck with source := { houseRules with article := "čl. 101 st. 1" }, enacted := 20241004 }

theorem settled_within_if_all_mail : Settled houseNoCheck checkAllMail :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, ⟨false⟩, trivial, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4232CrossCheck
