import BihLaw.Findings.Bih1768

/-!
# BIH-1770: mandatory permanent ban on running adult education programmes (USK Zakon o obrazovanju odraslih čl. 65 st. 3) vs a ban on a legal person's activity of at most six months (FBiH Zakon o prekršajima čl. 32 st. 4)

Formalized in MH-1284, with its twin BIH-1768, whose module holds the measures, the federal limit, the shape of a mandatory ban, the priority
question and the readings not taken; the federal provisions are quoted in the module of BIH-1765.

**The cantonal law.** Zakon o obrazovanju odraslih, Službeni glasnik Unsko-sanskog kantona 15/21, in force 15. 6. 2021.
* čl. 65 st. 3: 'Za prekršaje iz stava (1) ovog člana organizatoru obrazovanja odraslih izriče se zaštitna mjera trajne zabrane izvođenja programa
  obrazovanja odraslih i briše se iz Registra obrazovanja odraslih.' Čl. 66 st. 3 writes 'mogu se izreći' for the lighter offences, so
  'izriče se' is mandatory.
* čl. 65 st. 1 tač. c: 'počne da realizuje nove programe obrazovanja prije donošenja rješenja o ispunjenosti uslova za realizaciju novih programa
  obrazovanja (član 38. ovog zakona)'.
* čl. 16 st. 1: 'Organizator obrazovanja odraslih mogu biti ustanove, organizacije i drugi pravni subjekti, …' St. 2 tač. f also names
  entrepreneurs and craftsmen, who may be natural persons; the federal limit asks for a legal person, and the witness is one.

Čl. 72 ends proceedings begun before 15. 6. 2021 under the earlier law. A `Case` is an offence of the present law's čl. 65, so they are outside it;
the cross-check module writes čl. 72 as an exception (MH-1582).

The deletion from the Register is an administrative consequence and is not modelled. BIH-0274 is the clash of čl. 65 and 66 within the cantonal
law; the witness is an offence of čl. 65 st. 1 tač. c, which čl. 66 does not repeat, so that clash does not bear on this one.
-/

namespace BihLaw.Findings.Bih1770

open BihLaw Bih1765 Bih1768

def cantonalSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/21", article := "čl. 65 st. 3" }

/-- USK čl. 65 st. 3 (quoted above). Conditions: an organiser of adult education, an offence of st. 1. Compliant: the permanent ban only. -/
def cantonal : Norm Case Measure := mandatoryBan cantonalSource 20210615 1 (· = .permanentBan)

/-- The witness in words: an institution, a legal person, starts new programmes before the decision that the conditions for them are met (čl. 65
st. 1 tač. c). USK čl. 65 st. 3 orders the court to ban it from running programmes permanently; ZP čl. 32 st. 4 allows a ban of at most six
months. No measure honours both. -/
theorem conflict : GenuineConflict cantonal limitWithPermanent :=
  genuine_of_mandatory "Unsko-sanski" rfl fun d (hd : d = .permanentBan) h => by subst hd; exact h

/-- If čl. 65 st. 3 only allowed the permanent ban, the canton would still allow what the federal law forbids. -/
theorem conflict_if_only_allowed :
    GenuineConflict { cantonal with deontic := .permission fun _ d => d = .noBan ∨ d = .permanentBan } limitWithPermanent :=
  ⟨offender 1,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, .permanentBan, Or.inr rfl, id⟩,
    unsettled_of_order_ne (by decide) id id⟩

end BihLaw.Findings.Bih1770
