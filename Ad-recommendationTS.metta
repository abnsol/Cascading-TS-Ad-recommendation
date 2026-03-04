!(import! &self py_ops)
!(bind! rnd (py-atom numpy.random))

; true click rate
(TrueRate Ad-0 0.10)
(TrueRate Ad-1 0.18)
(TrueRate Ad-2 0.55) 
(TrueRate Ad-3 0.25)
(TrueRate Ad-4 0.06)

;; Intialize alpha-beta with equal probabilities
!(add-atom &self (HasAlpha Ad-0 1)) 
!(add-atom &self (HasBeta Ad-0 1))

!(add-atom &self (HasAlpha Ad-1 1)) 
!(add-atom &self (HasBeta Ad-1 1))

!(add-atom &self (HasAlpha Ad-2 1)) 
!(add-atom &self (HasBeta Ad-2 1))

!(add-atom &self (HasAlpha Ad-3 1)) 
!(add-atom &self (HasBeta Ad-3 1))

!(add-atom &self (HasAlpha Ad-4 1)) 
!(add-atom &self (HasBeta Ad-4 1))

; Beta sampling
(= (get-sample $item)
   (let* 
        (
            ($a (match &self (HasAlpha $item $aval) $aval)) ; get alpha
            ($b (match &self (HasBeta $item $bval) $bval))  ; get beta
            ($s ((py-dot rnd beta) $a $b))                  ; random beta sample
            ($_ (println! (Sample $item $s)))
        )
         $s))                                               ;sample for item

(= (sample-all-ads)     ; get all the samples
   (match &self (HasAlpha $item $a) (ItemSample $item (get-sample $item))))


; select the top 2 ads from all the ads
(= (update-top-2 ($best1 $best2) $new)
   (let* (
            ((ItemSample $n1 $v1) $best1)
            ((ItemSample $n2 $v2) $best2)
            ((ItemSample $nn $vn) $new)
        )
        (if 
            (> $vn $v1) 
            ($new $best1)
            (if (> $vn $v2) ($best1 $new) ($best1 $best2))
        )
    )
)

(= (make-decision)
   (let* (
        ($samples (collapse (sample-all-ads)))
        ($init-board ((ItemSample None -1.0) (ItemSample None -1.0)))
        ($final-board (foldl-atom $samples $init-board $acc $curr (update-top-2 $acc $curr)))
          ((ItemSample $ad1 $s1) (index-atom $final-board 0))
          ((ItemSample $ad2 $s2) (index-atom $final-board 1)))
         ($ad1 $ad2)))


; update
(= (add-success $item)
   (let* (
            ($old (match &self (HasAlpha $item $v) $v))
            ($_ (remove-atom &self (HasAlpha $item $old)))
        )

        (add-reduct &self (HasAlpha $item (+ $old 1)))
    )
)

(= (add-failure $item)
   (let* (($old (match &self (HasBeta $item $v) $v))
          ($_ (remove-atom &self (HasBeta $item $old))))
         (add-reduct &self (HasBeta $item (+ $old 1)))))

; Cascade idea
(= (update-cascade $list $clicked)
   (if (== (size-atom $list) 0)
       (println! "  Update-Done.")
       (let $head (car-atom $list)
            (if (== $head $clicked)
                (let $_ (println! (Clicked $head)) (add-success $head))
                (let* (($_ (println! (Skipped $head)))
                       ($_ (add-failure $head)))
                      (update-cascade (cdr-atom $list) $clicked))))))

; simulate clikc
(= (simulate-click $list $roll)
   (if (== (size-atom $list) 0)
       NoClick
       (let* (($head (car-atom $list))
              ($rate (match &self (TrueRate $head $r) $r)))
             (if (< $roll $rate) 
                 $head 
                 (simulate-click (cdr-atom $list) $roll)))))


(= (run-trial $round)
   (let* (($_ (println! (Round $round Start)))
          ($toptwoADs (make-decision))
          ($_ (println! (Top Two Ads $toptwoADs)))
          ($roll ((py-dot rnd random)))
          ($clicked (simulate-click $toptwoADs $roll))
          ($_ (println! (Result $clicked)))
          ($_ (update-cascade $toptwoADs $clicked)))
         Done))

; recursive loop
(= (loop $n $total)
   (if (> $n 0)
       (let $dummy (run-trial (+ (- $total $n) 1))
            (loop (- $n 1) $total))
       (println! (Status Finished))))

; call
!(loop 20 20)

!(println! "--- REPORT ---")
!(match &self (HasAlpha $ad $val) (FinalResult $ad Alpha $val))