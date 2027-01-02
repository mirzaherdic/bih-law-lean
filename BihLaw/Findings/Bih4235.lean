import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4235: an unmade bed or money kept: a light breach, at most a public reprimand (house rules of the prison in Sarajevo čl. 72 st. 1 b, h, čl. 74 st. 1) vs a serious breach punishable with a fine (FBiH law on the execution of sanctions čl. 93 st. 4 items 6 and 13, čl. 96 st. 2)

Formalized in MH-3683. Bylaw: Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo (broj 01-02-275-3/24 of 4. 10. 2024).
Law: Zakon o izvršenju krivičnih sankcija u FBiH (44/98, 42/99, 12/09, 42/11, 39/24).

* House rules čl. 72 st. 1: 'Lakši disciplinski prekršaji su: … b) Neprijavljivanje i držanje kod sebe novca, … h) Nepravljenje kreveta, …'
* st. 2: 'Ukoliko osuđene osobe učestalo ponavljaju lakše disciplinske prekršaje ti prekršaji će se tretirati kao teški disciplinski prekršaji.'
* čl. 74 st. 1: 'Za lake disciplinske prekršaje mogu se izreći disciplinske kazne: a) Ukor, b) Javni ukor.'
* čl. 60 st. 3: 'Osuđene osobe ne smiju kod sebe imati novac.' čl. 16 st. 2: 'Kreveti moraju biti uredno namješteni, …'
* Law čl. 93 st. 4: 'Teški disciplinski prekršaji su: … 6) posjedovanje kod sebe nedozvoljenih predmeta; … 13) neuredno održavanje prostorija za
  boravak, posteljine, odjeće i obuće; …'
* čl. 93 st. 5: 'Laki disciplinski prekršaji uređuju se pravilnikom o kućnom redu ustanove.'
* čl. 96 st. 2: 'Za teške disciplinske prekršaje mogu se izreći kazne: 1) novčana kazna; 2) upućivanje u samicu do 20 dana.' (st. 4: solitary only for items 1 to 8)

**Does the law leave this to house rules?** It leaves them the light breaches (čl. 93 st. 5) and more serious ones (st. 4 item 19). It gives no
word for taking an act off its own list. The other reading, st. 5 as room to treat slight cases of a listed breach as light, is the exception
`lightByHouseRules`, a control here (`no_collision_if_carved_out`).

**Inferences.** (1) The penalties listed for a class of breaches are the only ones for it: the act knows no penalty without a list. If čl. 74 st. 1
only allowed the reprimands and limited nothing, nothing would collide (`no_collision_if_only_granted`). (2) Money is a 'nedozvoljeni predmet',
since čl. 60 st. 3 forbids having it. (3) The bed of the witness is unmade and its bedding untidy: an unmade bed alone need not be item 13.

The model (`lightCap`, `seriousPower`) is general in the situation; `BihLaw.Findings.Bih4236` uses it for the prison in Zenica.

**Priority.** A law and a bylaw issued under it (čl. 100): no reconciling rule reaches across ranks; the law is the norm to apply (`law_prevails`).
-/

namespace BihLaw.Findings.Bih4235

inductive Penalty where
  | reprimand
  | publicReprimand
  | fine
  | solitary (days : Nat)
  deriving DecidableEq, Repr

/-- The penalties for light breaches: 'ukor' and 'javni ukor'. -/
def Light (p : Penalty) : Prop := p = .reprimand ∨ p = .publicReprimand

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24", article }

section Model

variable {S : Type}

/-- House rules class the acts of `listed` as light, so no penalty but a reprimand may be imposed for them. -/
def lightCap (src : Source) (listed : S → Prop) (exceptions : List (Exception S)) : Norm S Penalty :=
  { source := src, scope := listed, exceptions, deontic := .duty fun _ p => Light p }

/-- Law čl. 96 st. 2 and 4 with čl. 93 st. 4: for a serious breach a fine, and solitary confinement for items 1 to 8. -/
def seriousPower (article : String) (serious oneToEight : S → Prop) (exceptions : List (Exception S)) : Norm S Penalty :=
  { source := lawSrc article, enacted := 19981201, scope := serious, exceptions
    deontic := .permission fun s p => p = .fine ∨ ∃ d, p = .solitary d ∧ d ≤ 20 ∧ oneToEight s }

/-- čl. 93 st. 5 read as letting house rules treat as light an act that st. 4 lists (the reading not taken). -/
def lightByHouseRules (listed : S → Prop) : Exception S := { source := lawSrc "čl. 93 st. 5", holds := listed }

/-- An act on both lists: the law allows a fine, the house rules only a reprimand. -/
theorem genuine_of {src : Source} {article : String} {listed serious oneToEight : S → Prop} {exc : List (Exception S)} {s : S}
    (hb : src.rank = .bylaw) (hl : (lightCap src listed exc).applies s) (hs : serious s) :
    GenuineConflictAt (lightCap src listed exc) (seriousPower article serious oneToEight []) s :=
  ⟨⟨hl, Norm.applies_of_no_exceptions rfl hs, .fine, Or.inl rfl, fun h => h.elim Penalty.noConfusion Penalty.noConfusion⟩,
    unsettled_of_rank_ne (by simp [lightCap, seriousPower, lawSrc, hb]) (fun h => h) (fun h => h)⟩

/-- *Lex superior*: the law is the norm to apply to an act on both lists. -/
theorem prevails_of {src : Source} {article : String} {listed serious oneToEight : S → Prop} {exc : List (Exception S)} {s : S}
    (hj : src.jurisdiction = .fbih) (hb : src.rank = .bylaw) (hl : (lightCap src listed exc).applies s) (hs : serious s) :
    Prevails (seriousPower article serious oneToEight []) (lightCap src listed exc) s :=
  (superior_beats_posterior (a := seriousPower article serious oneToEight []) (b := lightCap src listed exc) hj.symm
    (by simp [lightCap, seriousPower, lawSrc, hb, Rank.Above, Rank.level]) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl hs) hl).2

/-- Control: if čl. 93 st. 5 lets house rules take acts out of st. 4, nothing collides. -/
theorem not_collide_carved {src : Source} {article : String} {listed serious oneToEight : S → Prop} {exc : List (Exception S)} (s : S) :
    ¬ Collide (lightCap src listed exc) (seriousPower article serious oneToEight [lightByHouseRules listed]) s :=
  fun ⟨hl, hs, _⟩ => hs.2 _ (List.Mem.head _) hl.1

end Model

structure Conduct where
  /-- 'Nepravljenje kreveta'. -/
  bedUnmade : Bool
  /-- 'neuredno održavanje … posteljine'. -/
  beddingUntidy : Bool
  /-- The prisoner keeps money. -/
  keepsMoney : Bool
  /-- The prisoner has not reported it. -/
  moneyUnreported : Bool
  /-- čl. 72 st. 2: light breaches often repeated. -/
  oftenRepeated : Bool
  deriving Repr

/-- House rules čl. 72 st. 1 b and h. -/
def listedLight (s : Conduct) : Prop := (s.keepsMoney = true ∧ s.moneyUnreported = true) ∨ s.bedUnmade = true

/-- Item 6 (money is an object čl. 60 st. 3 of the house rules forbids). It is among items 1 to 8. -/
def item6 (s : Conduct) : Prop := s.keepsMoney = true

/-- Items 6 and 13. -/
def listedSerious (s : Conduct) : Prop := item6 s ∨ s.beddingUntidy = true

def houseSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo",
    gazette := "not in the gazette: broj 01-02-275-3/24 of 4. 10. 2024", article }

/-- House rules čl. 72 st. 2: often repeated light breaches are treated as serious. -/
def repeated : Exception Conduct := { source := houseSrc "čl. 72 st. 2", holds := fun s => s.oftenRepeated = true }

def houseRules : Norm Conduct Penalty := lightCap (houseSrc "čl. 72 st. 1 tač. b, h, čl. 74 st. 1") listedLight [repeated]

def law : Norm Conduct Penalty := seriousPower "čl. 93 st. 4 tač. 6, 13, čl. 96 st. 2" listedSerious item6 []

/-- A prisoner leaves the bed unmade and the bedding in a heap, for the first time. -/
def witness : Conduct :=
  { bedUnmade := true, beddingUntidy := true, keepsMoney := false, moneyUnreported := false, oftenRepeated := false }

/-- A prisoner keeps a banknote and has not reported it, for the first time. -/
def moneyWitness : Conduct :=
  { bedUnmade := false, beddingUntidy := false, keepsMoney := true, moneyUnreported := true, oftenRepeated := false }

theorem house_applies {s : Conduct} (hl : listedLight s) (hr : s.oftenRepeated = false) : houseRules.applies s := by
  refine ⟨hl, ?_⟩
  intro e he hs
  simp only [houseRules, lightCap, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion (hr.symm.trans hs)

/-- For the witness's bed the law allows a fine, the house rules only a reprimand or a public reprimand. -/
theorem conflict : GenuineConflict houseRules law :=
  ⟨witness, genuine_of rfl (house_applies (Or.inr rfl) rfl) (Or.inr rfl)⟩

/-- The second case: money. -/
theorem conflict_money : GenuineConflictAt houseRules law moneyWitness :=
  genuine_of rfl (house_applies (Or.inl ⟨rfl, rfl⟩) rfl) (Or.inl rfl)

theorem law_prevails : Prevails law houseRules witness :=
  prevails_of rfl rfl (house_applies (Or.inr rfl) rfl) (Or.inr rfl)

/-- Control, the reading not taken: čl. 93 st. 5 lets the house rules treat these acts as light. -/
theorem no_collision_if_carved_out (s : Conduct) :
    ¬ Collide houseRules (seriousPower "čl. 96 st. 2" listedSerious item6 [lightByHouseRules listedLight]) s :=
  not_collide_carved s

/-- čl. 74 st. 1 read as a mere permission of the two reprimands. -/
def houseGrant : Norm Conduct Penalty := { houseRules with deontic := .permission fun _ p => Light p }

/-- Control, the reading not taken: two permissions never collide. -/
theorem no_collision_if_only_granted (s : Conduct) : ¬ Collide houseGrant law s := fun ⟨_, _, h⟩ => h

/-- Control: an unmade bed that is no 'neuredno održavanje posteljine', without money, is on the light list alone. -/
theorem no_collision_if_only_unmade (s : Conduct) (hm : s.keepsMoney = false) (hb : s.beddingUntidy = false) :
    ¬ Collide houseRules law s :=
  fun ⟨_, hs, _⟩ => hs.1.elim (fun h => Bool.noConfusion (hm.symm.trans h)) (fun h => Bool.noConfusion (hb.symm.trans h))

/-- Control: often repeated, the breach is serious under the house rules too. -/
theorem no_collision_if_repeated (s : Conduct) (h : s.oftenRepeated = true) : ¬ Collide houseRules law s :=
  not_collide_of_defeated_left ⟨repeated, by simp [houseRules, lightCap], h⟩

end BihLaw.Findings.Bih4235
