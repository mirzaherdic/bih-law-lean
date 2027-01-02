import BihLaw.Findings.Bih4235

/-!
# BIH-4236: an untidy dormitory and bed: a light breach (house rules of the prison in Zenica čl. 94 item 3), so at most a public reprimand (FBiH law on the execution of sanctions čl. 96 st. 1) vs a serious breach punishable with a fine (čl. 93 st. 4 item 13, čl. 96 st. 2)

Formalized in MH-3683, on the model of `BihLaw.Findings.Bih4235` (the same question for the prison in Sarajevo).
Bylaw: Pravilnik o kućnom redu Kazneno-popravnog zavoda zatvorenog tipa Zenica (broj 01-02-5103/17 of 7. 12. 2017).
Law: Zakon o izvršenju krivičnih sankcija u FBiH (44/98, 42/99, 12/09, 42/11, 39/24).

* House rules čl. 94: 'Lahki disciplinski prekršaji su: … 3. neurednost spavaonice i kreveta …'
* They have no list of penalties and send to the law (čl. 95; čl. 100 st. 1: 'disciplinska kazna u skladu sa Zakonom').
* Law čl. 96 st. 1: 'Za lake disciplinske prekršaje mogu se izreći kazne: 1) ukor; 2) javni ukor.'
* čl. 93 st. 4 item 13: 'neuredno održavanje prostorija za boravak, posteljine, odjeće i obuće'; st. 5 and čl. 96 st. 2: quoted in `Bih4235`.

**How the clash arises.** The classing as light is the bylaw's; what follows from it (only a reprimand) is the law's čl. 96 st. 1. So the cap is
sourced to the house rules, which alone bring the act under it. The closed list of penalties is an inference, as in `Bih4235`
(`no_collision_if_only_granted`).

**The words.** 'Neurednost spavaonice i kreveta' and item 13 name nearly the same act. 'I' is read strictly: the witness has both untidy. Whether a
dormitory is a 'prostorija za boravak' does not matter, since the bedding is named by itself.

No rule on repeated light breaches stands in čl. 94 or 95, so there is no exception of that kind.
-/

namespace BihLaw.Findings.Bih4236

open BihLaw.Findings.Bih4235 (Penalty Light lightCap seriousPower lightByHouseRules genuine_of prevails_of not_collide_carved)

structure Conduct where
  /-- The prisoner keeps the dormitory untidy. -/
  dormitoryUntidy : Bool
  /-- The prisoner keeps the bed untidy ('neurednost … kreveta'). -/
  bedUntidy : Bool
  /-- 'neuredno održavanje … posteljine'. -/
  beddingUntidy : Bool
  deriving Repr

/-- House rules čl. 94 item 3. -/
def listedLight (s : Conduct) : Prop := s.dormitoryUntidy = true ∧ s.bedUntidy = true

/-- Law čl. 93 st. 4 item 13, by the bedding alone. -/
def listedSerious (s : Conduct) : Prop := s.beddingUntidy = true

/-- House rules čl. 94 item 3, with the law's čl. 96 st. 1 on the penalties for light breaches. -/
def houseRules : Norm Conduct Penalty :=
  lightCap { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno-popravnog zavoda zatvorenog tipa Zenica",
             gazette := "not in the gazette: broj 01-02-5103/17 of 7. 12. 2017", article := "čl. 94 tač. 3" } listedLight []

/-- Item 13 is not among items 1 to 8, so a fine only. -/
def law : Norm Conduct Penalty := seriousPower "čl. 93 st. 4 tač. 13, čl. 96 st. 2" listedSerious (fun _ => False) []

/-- A prisoner keeps the dormitory, the bed and its bedding untidy. -/
def witness : Conduct := { dormitoryUntidy := true, bedUntidy := true, beddingUntidy := true }

/-- The law allows a fine for the witness's conduct; as a light breach it may be met only with a reprimand or a public reprimand. -/
theorem conflict : GenuineConflict houseRules law :=
  ⟨witness, genuine_of rfl (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩) rfl⟩

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails law houseRules witness :=
  prevails_of rfl rfl (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩) rfl

/-- Control, the reading not taken: čl. 93 st. 5 lets the house rules treat the act as light. -/
theorem no_collision_if_carved_out (s : Conduct) :
    ¬ Collide houseRules (seriousPower "čl. 96 st. 2" listedSerious (fun _ => False) [lightByHouseRules listedLight]) s :=
  not_collide_carved s

/-- The list of čl. 96 st. 1 read as a mere permission of the two reprimands. -/
def houseGrant : Norm Conduct Penalty := { houseRules with deontic := .permission fun _ p => Light p }

/-- Control, the reading not taken: two permissions never collide. -/
theorem no_collision_if_only_granted (s : Conduct) : ¬ Collide houseGrant law s := fun ⟨_, _, h⟩ => h

/-- Control: if the bedding is in order, item 13 is not met by the bed. -/
theorem no_collision_if_bedding_tidy (s : Conduct) (h : s.beddingUntidy = false) : ¬ Collide houseRules law s :=
  fun ⟨_, hs, _⟩ => Bool.noConfusion (h.symm.trans hs.1)

end BihLaw.Findings.Bih4236
