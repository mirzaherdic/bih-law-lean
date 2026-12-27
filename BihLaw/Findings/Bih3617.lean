import BihLaw.Defeasible

/-!
# BIH-3617 (rejected): the licensee's bankruptcy (Brčko Zakon o obligacionim odnosima čl. 711 st. 3 vs Zakon o stečaju čl. 124 st. 1)

Formalized in MH-2442 from the corpus text of the Zakon o obligacionim odnosima (ekavian, from a Serbian Government body, not a gazette page) and
Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25).

The licensor rescinds because of the bankruptcy, after the trustee chose performance. The answer follows BIH-3392 (FBiH, MH-2382).

Čl. 124 st. 1 is itself a permission: the trustee 'može … da ispuni ugovor i da zahtijeva ispunjenje od druge strane'. It does not forbid the partner to use a right to end
the contract that another law gives. Where the bankruptcy law wants that, it says so: čl. 64 st. 1 ('ne može otkazati', the preliminary proceedings) and čl. 132 ('druga strana ne
može otkazati', leases). Čl. 136 st. 1 voids contracts that exclude čl. 124 to 135, not rights from a law. The trustee may demand performance as long as the
licence lasts; the licensor may end it. Two permissions do not collide (`not_genuine`). This is an inference from the law's structure, not a clause.

The reading not taken is proved as a control: if the trustee's choice bound the partner (`genuine_if_partner_bound`), čl. 711 st. 3 would be the special and
earlier rule and the conflict genuine.

That the SFRJ law applies in the District as its own law is an inference (`corpus/sources/brcko.md`). The rejection does not need it: if the law did not apply, there would be
no second norm.
-/

namespace BihLaw.Findings.Bih3617

open BihLaw

/-- A contract of a debtor over whom bankruptcy proceedings are open. Čl. 711 st. 3 also names regular liquidation, a different fact, where čl. 124 has
nothing to say; it is outside this type. -/
structure Case where
  /-- A running licence contract of which the debtor is the licensee ('sticalac licence'). -/
  licence : Bool
  /-- 'stečajni dužnik … nisu ispunili ili nisu u potpunosti ispunili': the debtor still owes something. -/
  debtorOwes : Bool
  /-- The same for its partner. -/
  partnerOwes : Bool
  /-- The licensor of a running licence still owes something, also when the fee is paid: čl. 694 st. 3, 'dužan čuvati i braniti pravo ustupljeno sticaocu
  licence od svih zahteva trećih lica'. -/
  runningOwes : licence = true → partnerOwes = true
  /-- The trustee declared that performance is chosen (čl. 124 st. 1, 2). -/
  chosen : Bool

def zoo (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o obligacionim odnosima"
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89", article }

def stecaj (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o stečaju"
    gazette := "Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)", article }

/-- What the parties do. -/
inductive Act where
  /-- The trustee asks for performance. -/
  | demand
  /-- The licensor rescinds. -/
  | rescind
  | nothing
  deriving DecidableEq, Repr

/-- Čl. 711 st. 3: 'U slučaju stečaja ili redovne likvidacije sticaoca licence davalac licence može raskinuti ugovor.' In force 1. 10. 1978 (čl. 1109). -/
def mayRescind : Norm Case Act :=
  { source := zoo "čl. 711 st. 3"
    enacted := 19781001
    scope := fun s => s.licence = true
    deontic := .permission fun _ a => a = .rescind }

/-- Čl. 124 st. 1: 'Stečajni upravnik može, ako stečajni dužnik ili njegov saugovarač u vrijeme otvaranja stečajnog postupka nisu ispunili ili nisu u
potpunosti ispunili dvostrano obavezujući ugovor, umjesto stečajnog dužnika da ispuni ugovor i da zahtijeva ispunjenje od druge strane.' Read as printed:
'ili', one of the two is enough. In force 29. 6. 2019 (16/19; no later amendment changes the result, since any date is after 1978). -/
def trusteeMayDemand : Norm Case Act :=
  { source := stecaj "čl. 124 st. 1"
    enacted := 20190629
    scope := fun s => s.debtorOwes = true ∨ s.partnerOwes = true
    deontic := .permission fun _ a => a = .demand }

/-- Two permissions, neither of which forbids what the other allows. -/
theorem no_collision (s : Case) : ¬ Collide mayRescind trusteeMayDemand s := fun h => h.2.2

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict mayRescind trusteeMayDemand := fun ⟨s, h⟩ => no_collision s h.1

/-! ## The reading not taken -/

/-- Čl. 124 st. 1 if the trustee's choice bound the partner to the contract. -/
def partnerBound : Norm Case Act :=
  { trusteeMayDemand with deontic := .duty fun s a => s.chosen = true → a ≠ .rescind }

/-- A patent licence with a yearly fee and three years left; the trustee chose performance. -/
def patent : Case := { licence := true, debtorOwes := true, partnerOwes := true, runningOwes := fun _ => rfl, chosen := true }

/-- Control: then the special rule (a running licence is always a contract not yet fully performed) is the earlier, the general one the later. -/
theorem genuine_if_partner_bound : GenuineConflict mayRescind partnerBound :=
  ⟨patent,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (Or.inl rfl), .rescind, rfl, fun h => h rfl rfl⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun s h => Or.inr (s.runningOwes h), { patent with licence := false, runningOwes := fun _ => rfl }, Or.inl rfl,
        fun h => Bool.noConfusion h⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih3617
