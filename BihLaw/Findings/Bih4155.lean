import BihLaw.Findings.Bih4154

/-!
# BIH-4155: a public event reported late must be banned (TK Zakon o javnom okupljanju čl. 33 tač. a) vs freedom of expression, limited only where necessary (European Convention čl. 10, Covenant čl. 19)

Formalized in MH-3664. Treaty norms, open terms, the witness, the general proof, the controls and the judgments read: `BihLaw/Findings/Bih4154.lean`.

**The cantonal law** (Službene novine Tuzlanskog kantona 1/12, 11/15):
* čl. 33: 'Zabranit će se održavanje javne priredbe, ako: a) nije blagovremeno i uredno prijavljena'. Danger (d), the place (c) and measures not carried out (b) are grounds of their own.
* čl. 31 st. 2: 'Javna priredba se prijavljuje najkasnije sedam dana prije početka njenog održavanja.' No shorter time for special reasons.
* čl. 29 st. 1: 'Pod javnim priredbama podrazumijevaju se okupljanja organizirana radi ostvarivanja prihoda u okviru registrirane djelatnosti.' Unlike the other two laws, it does not ask that the event need extra security, so the ban also reaches small
  events that need none (`conflict_small`): there is then nothing to coordinate (Tatár and Fáber v. Hungary, § 40), and the case is the strongest of the three.
* čl. 34 applies čl. 16 to 28 'shodno' to events: the police station or the police administration rules (čl. 18 st. 1), at the latest 48 hours before (st. 2).
* čl. 5 st. 1: 'Samo ovim zakonom mogu se propisati ograničenja slobode javnog okupljanja koja su nužna u demokratskom društvu …' says which act may lay limits down and gives the police no test in the single case: an inference
  (`Bih4154.no_collision_if_art5_is_a_condition` for the other reading).
-/

namespace BihLaw.Findings.Bih4155

open BihLaw BihLaw.Findings.Bih4154

def tkSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Tuzlanskog kantona 1/12, 11/15", article := "čl. 33 tač. a, čl. 31 st. 2" }

/-- Čl. 33 tač. a with čl. 31 st. 2 (seven days), čl. 29 st. 1 (the definition, without a need for security), čl. 34 and 18 st. 2 (48 hours). -/
def ban : Norm Event Banned := lateReportBan tkSource false 48

/-- The witness in words: a theatre company whose registered business is performing reports an evening of political satire with sold tickets, in full, six days before it instead of seven. Nothing suggests a danger. Čl. 33 tač. a has the police forbid it.
If that is not necessary in a democratic society in this case, čl. 10 of the Convention forbids them to. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict ban freedom :=
  conflict_of "Tuzlanski" _ rfl false (by decide) h

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds witness) : GenuineConflict ban freedomCovenant :=
  conflict_covenant_of "Tuzlanski" _ rfl false (by decide) h

/-- The same evening before forty people, with no need for any extra security. -/
def smallWitness : Event := { witness with needsMeasures := false }

/-- The stronger case: an evening so small that it needs no security from anyone. -/
theorem conflict_small (h : ¬ necessary.Holds smallWitness) : GenuineConflict ban freedom :=
  ⟨smallWitness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun hf => Bool.noConfusion hf, by decide, fun hk => absurd hk.1 (by decide)⟩,
      ⟨rfl, fun e he => by rw [List.mem_singleton.1 he]; exact h⟩, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun hs => Jurisdiction.noConfusion hs) (fun hy => hy) (fun hy => hy)⟩

end BihLaw.Findings.Bih4155
