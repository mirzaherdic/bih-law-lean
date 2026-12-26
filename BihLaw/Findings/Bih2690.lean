import BihLaw.Findings.Bih2680

/-!
# BIH-2690: an employee, office holder or contractor of a higher education institution in Bosansko-podrinjski kanton Goražde charged with a listed offence punishable by up to five years: mandatory suspension or end of the contract (Закон о високом образовању čl. 59 st. 3, 7, 10) vs consequences of proceedings only from the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-1950. Cantonal act: Закон о високом образовању (Službene novine Bosansko-podrinjskog kantona Goražde 3/26). Čl. 59 st. 3, 7, 8, 9 and 10 were read
against čl. 59 of the law of Tuzlanski kanton (BIH-2680): the same conditions, the same list of offences, the same measures and the same 50 % of the basic pay, in Serbian and in Cyrillic. The norms,
the readings and the controls are therefore those of `BihLaw/Findings/Bih2680.lean`, with this act as the source.

* čl. 59 st. 3: 'У случају када је против запосленика високошколске установе потврђена оптужница за кривична дјела подмићивања и против службене и друге одговорне дужности, …
  кривотворење исправе, посебни случајеви кривотворења исправе или за друга кривична дјела за која се може изрећи казна затвора већа од пет година, ректор универзитета, односно
  директор високе школе као високошколске установе обавезан је донијети одлуку о суспензији тог запосленика до окончања кривичног поступка.'
* čl. 59 st. 7: 'Одредба става (3) овог члана сходно се примјењује и на носиоце функција у високошколској установи, у којем случају орган надлежан за његово именовање и разрјешење
  доноси одлуку о суспензији (најдуже до истека мандата)'.
* čl. 59 st. 10: 'У случају из ставова (2), (3) и (4) овог члана, са лицима која на високошколској установи нису у радном односу, али су ангажована по основу неког другог уговора,
  високошколска установа је обавезна по сазнању постојања таквог случаја, без одлагања, уговор једнострано раскинути.'
* ZKP čl. 19: quoted in `Bih2680.lean`.

**Priority.** Two legal orders and no clause of either act on the other. That this law (2026) is later than the ZKP decides nothing across legal orders.
-/

namespace BihLaw.Findings.Bih2690

open BihLaw Bih2680

def bpk (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о високом образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26", article }

theorem unsettled_bpk (n : Norm Person Decision) (a : String) (hs : n.source = bpk a) (hy : ∀ x, ¬ n.yields x) (r : Prop) :
    ¬ Settled n (notBefore r) ∧ ¬ Settled (notBefore r) n :=
  unsettled_of_order_ne (by rw [hs]; exact fun h => Jurisdiction.noConfusion h) (hy _) (fun h => h)

/-- The witness in words: the indictment of a lecturer for forging a document (Krivični zakon FBiH čl. 373 st. 1, a fine or up to three years) is confirmed. There is no detention, no ban
by the court, no judgment and no other ground for a suspension. St. 3 names the offence and obliges the rector or director to suspend; under ZKP čl. 19 such a consequence begins only on the day of the
convicting judgment. -/
theorem conflict : GenuineConflict (suspendEmployee (bpk "čl. 59 st. 3")) (notBefore True) :=
  ⟨charged .employee,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl rfl⟩, notBefore_applies (by decide) rfl rfl rfl, no_decision rfl⟩,
    unsettled_bpk _ _ rfl (fun _ h => h) True⟩

/-- The same for an office holder (st. 7). -/
theorem conflict_office_holder : GenuineConflict (suspendOfficeHolder (bpk "čl. 59 st. 7")) (notBefore True) :=
  ⟨charged .officeHolder,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl rfl⟩, notBefore_applies (by decide) rfl rfl rfl, no_decision rfl⟩,
    unsettled_bpk _ _ rfl (fun _ h => h) True⟩

/-- The same for a person engaged under another contract, which must be ended (st. 10). -/
theorem conflict_contractor : GenuineConflict (endContract (bpk "čl. 59 st. 10")) (notBefore True) :=
  ⟨charged .contractor,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, rfl, Or.inl rfl⟩, rfl⟩, notBefore_applies (by decide) rfl rfl rfl, no_decision rfl⟩,
    unsettled_bpk _ _ rfl (fun _ h => h) True⟩

/-- The reading not taken, for any paragraph of this act: a measure of the employer outside čl. 19. -/
theorem no_conflict_if_employer_measure (n : Norm Person Decision) : ¬ GenuineConflict n (notBefore False) :=
  Bih2680.no_conflict_if_employer_measure n

end BihLaw.Findings.Bih2690
