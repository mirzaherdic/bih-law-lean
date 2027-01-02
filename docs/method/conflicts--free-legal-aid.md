# Method: what counts as a conflict: free legal aid in the cantons.

Part of `docs/method/conflicts.md`, which names the other parts; moved here word for word from `docs/method/conflicts--cantonal-laws.md`.

## Free legal aid in the cantons

Decided in MH-3537 for Kanton 10 and Županija Posavska, in MH-3538 for Unsko-sanski, Bosansko-podrinjski and Hercegovačko-neretvanski kanton, and in MH-3669 for Kanton Sarajevo, Zeničko-dobojski and Tuzlanski kanton. Compare each law's own words first:

- **Poor means defined by need in the glossary and by a fixed limit in its own article** (MH-3540, BIH-4028 to 4030; the same pair in BIH-4173, MH-3671): the limit may be the measure of the test of need ('Utvrđivanje lošeg imovinskog stanja', 'kada to
  utvrdi nadležni organ'), which would leave one meaning, but no words say so. The test of need is an open term and the only thing in which the two differ, so `BihLaw/Definitions.lean` cannot take the pair. The findings stay `candidate`s without `lean`.
  It does not reach a glossary with an alternative that is a plain fact ('nema prihoda ili …', Zeničko-dobojski kanton; MH-3671, BIH-4177, proved once): take a witness without income who owns something open to enforcement, and write each open term
  as an arbitrary function the theorem holds for. Prove as controls the limit as the measure, the limit only for who gets the aid, and 'nema prihoda' as an example of need; without words that decide, the finding stays a `candidate`.
- **Means of a household member who is the opponent** (Kanton 10 and Unsko-sanski kanton čl. 14 st. 3, 4, Zeničko-dobojski čl. 15 st. 3, 4, Tuzlanski čl. 16 st. 2, 3; BIH-4021, 4027, 4178, 4182, rejected): the paragraph that leaves them out limits the bar for members of means too, since only the bar counts a member's property. An inference. If
  it reached only the income test, the bar would stand beside it and nothing would collide either. Prove both, and the two side by side as a control.
- **Repayment from improved means against no repayment after a lost case** (BIH-4023, 4024, 4031, 4032, 4174, proved once): losing may only give no duty by itself, or free the loser from every duty. The words point to neither for certain. Prove both as controls.
- **A printed form that declares want of means, for an applicant by status** (Zeničko-dobojski rulebook čl. 4, Obrazac 3 against law čl. 16 st. 2, 3; MH-3669, BIH-4181, proved once): the law's duty to enclose a statement of means names every
  applicant, or only those who claim poor means; the printed sentence may be corrected, or not. No words decide. Prove each as a control; the finding stays a `candidate`, also after a cross-check. A blank on the form that a true figure can fill is no collision.
- **Refusal 'ako nisu ispunjeni kriteriji' of the article on status alone, beside an own article on poor means** (Unsko-sanski kanton čl. 14 st. 1, 16 st. 1 a; BIH-4026, rejected): the right by means adds something only for those without a status, whom
  the refusal would all shut out, so it is the special ground and prevails. An inference: prove the two side by side as a control. Not where the refusal names both articles.
- **No appeal for refusal and withdrawal, and an appeal of the 'korisnik' against the same decisions** (Unsko-sanski kanton čl. 16 st. 4, 19 st. 2; BIH-4025, proved once): with 'korisnik' as the law defines it (aid was granted) the conditions cross; with anyone
  the decision addresses, or with the ban compared for withdrawals alone, the ban is narrower and prevails. Prove all three; without words that decide, the finding stays a `candidate`.
- **Proof of a status 'uz priložene dokaze' against ZUP čl. 158 st. 4** (Unsko-sanski, Bosansko-podrinjski, Hercegovačko-neretvanski kanton; MH-3539, BIH-4036 to 4038, proved once; Kanton Sarajevo, Tuzlanski kanton; MH-3670, BIH-4176, 4183, proved once): that the Institute must require the proof of
  the applicant is an inference, weaker than where a rulebook lists the documents (BIH-1575). Prove as controls that anyone may supply it and that 'u skladu' with the ZUP leaves the proof to the ZUP. Take a status whose record the corpus shows.
- **A form that says 'Dokument pribavlja podnosilac zahtjeva' beside each document** (Zeničko-dobojski kanton, Obrazac 2; MH-3670, BIH-4180, proved once): stronger, since it names who obtains the paper, but the boxes may only list what the file can hold: the
  same control. Its last line has what a cantonal body holds obtained ex officio (an `Exception`), so take a paper of a federal body, the tax certificate.
- **A cantonal power copied from the state law without its limit** (Kanton 10 school law čl. 41 st. 4, 'raniji ili odgođeni početak' without 'jednu godinu', against Okvirni zakon čl. 16 st. 4; MH-3693, BIH-0864, proved twice): the silence may allow any length or
  leave the state's limit standing. Prove both; the finding stays a `candidate`, also where an amendment took the limit out while the canton's rulebook still has it. Where the canton names the longer time itself (BIH-0727), it collides.
