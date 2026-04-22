
/*******************************************************************************************************************
The Changing Links Between Socioeconomic Status and Single Women's Entry Into Parenthood (Musni and Schnor, 2025)
********************************************************************************************************************/

/*********************************************************
ANALYSIS FILE
April 2026
*********************************************************/

cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"
use DM_compressed2005to2015.dta, clear 


/* BOOKMARKS

	1 - descriptives
	2 - survival analysis

*/


****************************************************
**# Bookmark #1 Descriptives
****************************************************

//Note: important to stset to define sample

//Data management

	set showbaselevels on, permanently
	recode wominc_less1 (1=2), gen(wominc2_less1) //reducing income categories to 4. Merging first 2 categories
	recode womedu2 (.=99) //categorizing missing income to make sure all women are captured 

//Inclusion and exclusion criteria 

	gen inclu = womres!="" & alive==1 & alreadymom==0 & datebeg!=. & partstat==0  //just the single periods
	gen inclu3 = womres!="" & alive==1 & alreadymom==0 & datebeg!=.  //all periods, including partnered
	drop if singmom==1 & agemonthyr==49   
	drop if region == 99 
	//NOTE: entry at 25th bday, exit at 49th bday. Capturing women aged 25 to 48 (before 49th bday).
 
//Describing all women in the sample 

	//stset, split time intervals, stset
	stset monthyr if inclu==1, id(ID_DEMO_C) failure(singmom==1) ///
	      origin(time bday25) exit(time bday49) time0(datebeg)        	  
	capture drop newtime
	stsplit newtime, at(0 5 10 15) 
	capture drop t*
	tab newtime, gen(t)
	stset monthyr if inclu==1, id(ID_DEMO_C) failure(singmom==1) ///
	      origin(time bday25) exit(time bday49) time0(datebeg) 
		 		  
	//   587,390 subjects,  43,810  failures in single-failure-per-subject data
	
	
	//tagging women in the sample
	capture drop sample_inclu 
	bysort ID_DEMO_C (monthyr): egen sample_inclu = total(_st)   //counts the number of observations per individual
	capture drop firstobs 
	bysort ID_DEMO_C (monthyr): gen firstobs = [_n]==1 & sample_inclu>0
			
	//descriptives along fixed variables 
	tab1 womedu2 cohort region if firstobs==1 
	tab womedisced if firstobs==1, m
	
	//source of income (for non-missing observations) 
	tab womincrank_less1 if _st==1 & wominc2_less1!=99
	
	
//Checking extremes, missing data, data exits

	//who are women who are at the extremes of income and education?
	tab wominc2_less1 if _st==1 & womedu2==1   //income of low educated 
	tab wominc2_less1 if _st==1 & womedu2==4  //income of high educated 

	
	//any recent breakups?
	tab partbef if sample_inclu>0, m  //note that some . (from censored obs before entry) had been recorded as 0
	
	//who are women with missing info on educ and income?
	tab womedu2 if _st==1 
	tab agemonthyr if _st==1 & womedu2==99 
	tab region if womedu2==99 & firstobs==1
	//20% of sample have missing education (120,000), 80% of whom are born abroad.
	//In the observations, the missing observations drop to 14%.
	tab wominc2_less1 if _st==1  //time-varying variable for income - only 11% missing income out of of observations
	//60% of women in the sample with missing income were born abroad
	tab region if _st==1 & wominc2_less1==99 
	
	//Who exited and returned to the dataset? Take value 1.
	//if _st==0 in prev obs
	capture drop reenter 
	gen reenter = .
	bysort ID_DEMO_C (monthyr): replace reenter = 1 if _st==1 & _st[_n-1]==0 
	bysort ID_DEMO_C (monthyr): replace reenter = 0 if _st==1 & _st[_n-1]==1 
	bysort ID_DEMO_C (monthyr): replace reenter = 2 if reenter==1 & datebeg[_n-1]==.  //left-censored
	tab reenter 
	
	//permanent exit (remember there are 587,390  subjects)

		//first birth - 146,829
		tab singmom if sample_inclu>0  //ever in the sample, had a first child  
	
		//death - 3,119 
		tab alive if sample_inclu>0
		*br ID_DEMO_C datebeg monthyr agemonthyr partstat womres alive _st sample_inclu reenter if alive==0
		
		//turned 49 - 4,993 
		tab agemonthyr if sample_inclu>0

	
//Describing single moms

	//Total single moms out of first births in the sample 
	capture drop sm2
	gen sm2 = singmom if inclu3==1 & monthyr-bthmonthyr>300 & monthyr-bthmonthyr<588 //note: 300 months is 25th bday, 600 is 50th
	tab agegrp3 if sm2==1  
	tab sm2  //gets the43k
	sum agemonthyr if sm2==1
	
	//Key variables, crossed with age 
	foreach x of varlist womedu2 wominc2_less1 womincrank_less1 region cohort period partbef {
		tab `x' agegrp3 if sm2==1, col
	}
		
	//numbers by age and year
	tab agemonthyr if sm2==1
	tab yr if sm2==1
	
	//partnered adjustment - set to 99 if 12 months before, the woman was not in the sample
	bysort ID_DEMO_C (monthyr): replace partbef = 99 if partbef==0 & monthyr-12<monthyr[1]
	tab partbef agegrp3 if sm2==1, col


//Describing women in younger and older ages 

	//older
	
	stset monthyr if inclu==1, id(ID_DEMO_C) failure(singmom==1) origin(time bday35) exit(time bday49) time0(datebeg) 
	//165,741 subjects, 9,541 failures 
	capture drop sample_inclu_35
	bysort ID_DEMO_C (monthyr): egen sample_inclu_35 = total(_st)   
	capture drop firstobs_35
	bysort ID_DEMO_C (monthyr): gen firstobs_35 = [_n]==1 & sample_inclu_35>0

	//descriptives along fixed variables 
	tab1 womedu2 cohort region if firstobs_35==1 
	tab womedisced if firstobs_35==1, m

	//younger, just for the sake of comparison 
	//note that there are some overlaps in terms of the number of women who are in <35 and 35+
	//this is normal (some people spend 10 years in the dataset, for instance)
	
	stset monthyr if inclu==1, id(ID_DEMO_C) failure(singmom==1) origin(time bday25) exit(time bday35) time0(datebeg) 
	capture drop sample_inclu_25
	bysort ID_DEMO_C (monthyr): egen sample_inclu_25 = total(_st)   
	capture drop firstobs_25
	bysort ID_DEMO_C (monthyr): gen firstobs_25 = [_n]==1 & sample_inclu_25>0

	//descriptives along fixed variables 
	tab1 womedu2 cohort region if firstobs_25==1 
	tab womedisced if firstobs_25==1, m
	
	
//Focusing on 35+
	
	
	//Are they healthy? Insight from 2001 census
	
		//Getting variables from 2001
		merge m:1 ID_DEMO_C using "/mnt/DEMO_FAMILYTIES/t_2021_092_c2001_cnew.dta", keepusing(Q2 Q3A Q3B Q3C)
		/* health vars
		Q2	General health status (L - vgood, M - good, P - ave, Q - bad, R - very bad, Z - no resp)
		Q3A	Long-term illnesses or disabilities (y - yes, n - no, z - no resp)
		Q3B	Difficulty in daily activities due to illness
		Q3C	Bed-ridden due to illness
		*/
		drop if _merge==2 
		drop _merge 
		encode Q2, gen(healthstatus)
		encode Q3A, gen(longtermill)
		encode Q3B, gen(difficultyill)
		replace healthstatus = 99 if healthstatus == .
		replace longtermill = 99 if longtermill == .
		replace difficultyill = 99 if difficultyill == .
		cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"
		save DM_compressed2005to2015.dta, replace 
	
		//13% of these women have long term illness 
	
		//Tabulation
		tab1 healthstatus longtermill difficultyill if firstobs_35==1
		tab1 womedu2 cohort region if longtermill!=2 & firstobs_35==1   //checking to see if the proportions are different if we exclude ill
		tab womedu2 wominc_less1 if firstobs_35==1, col
		tab womedu2 wominc_less1 if _st==1, col //capturing time varying observations - how many combinations
	
	
****************************************************
**# Bookmark #2 Survival analysis
****************************************************
//Note: drop scaling!


cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"
use DM_compressed2005to2015.dta, clear 


//first stset: including months when single, alive, in belgium, not yet a mother  
	
	stset monthyr if inclu==1, id(ID_DEMO_C) failure(singmom==1) ///
	      origin(time bday25) exit(time bday49) time0(datebeg) 
	      	      
//splitting time intervals, then stset again 

	capture drop newtime
	stsplit newtime, at(0 5 10 15) 
	capture drop t*
	tab newtime, gen(t)
	stset monthyr if inclu==1, id(ID_DEMO_C) failure(singmom==1) ///
	      origin(time bday25) exit(time bday49) time0(datebeg) 
	
	*stjoin 
	tab wominc_less1 if _st==1
	
//PCE Rate 

	streg t1 t2 t3 t4, d(e) nohr noconstant 
	streg t1 t2 t3 t4, d(e) nocons 
	predict hazard, hazard 
	line hazard _t, sort title("Piecewise Constant Exponential Rate") scheme(tab2)   
	sts graph, hazard scheme(tab3) ci title("Unadjusted Hazards Across Ages") addplot(line hazard _t, sort)
	sts graph //kaplan meier
	
//plotting hazards unadjusted 	
	
	stset monthyr if inclu==1, id(ID_DEMO_C) failure(singmom==1) ///
	      origin(time bday25) exit(time bday49) time0(datebeg) 
	      //scale(12) 
	 
	sts graph if womedu2!=99, hazard by(womedu2) scheme(tab2) ///
	           title("Unadjusted Hazards: Education") saving(05hazards_edu, replace) //use graph editor to edit width
		   
	sts graph if wominc2_less1!=99, hazard by(wominc2_less1) scheme(tab2) ///
	           title("Unadjusted Hazards: Income Category") saving(05hazards_inc, replace) //use graph editor to edit width

//Multivariate - educ, income, age interactions
	      
	streg ib2.womedu2, d(e) baselevels    		//education only	
	streg ib3.wominc2_less1, d(e) baselevels   	//income only
	
	streg ib2.womedu2 i.proximity i.period i.region, d(e) baselevels  //education with controls 
	streg ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels //income with controls 
	
	streg ib2.womedu2 i.proximity i.period ib2.region, d(e) baselevels  //education with controls 
	streg ib3.wominc2_less1 i.proximity i.period ib2.region, d(e) baselevels //income with controls 
	
	streg ib2.womedu2 ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels //edu, income with controls 

	streg ib2.agegrp3#ib2.womedu2 i.proximity i.period i.region, d(e) baselevels  //age#education
	*coefplot, eform xline(1, lp(solid)) drop(*.proximity *.period *.region _cons) baselevels ///
	          scheme(white_piyg) msize(vlarge) xscale(log) saving(05edu_age_inter, replace )
	//streg ib2.agegrp3#ib2.womedu2 ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels  //age#education, control income

	streg ib2.agegrp3#ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels  //age#income
	*coefplot, eform xline(1, lp(solid)) drop(*.edutvc *.proximity *.period *.region _cons) baselevels ///
	         scheme(white_piyg) msize(vlarge) xscale(log) xscale(range(0.05 0.2 0.5 1)) saving(05inc_age_inter, replace )
	//streg ib2.agegrp3#ib3.wominc2_less1 ib2.womedu2 i.proximity i.period i.region, d(e) baselevels  //age#income, with edu control

	
//Multivariate per age group - I don't stsplit again, because my baseline hazards (per 5 yr age group) were already defined earlier

	//25 to 29 
	
		//stset
		capture drop bday30
		gen double bday30 = (ym(year(bthdate)+30), (month(bthdate)))
		format bday30 %tm
		stset monthyr if inclu==1, id(ID_DEMO_C) failure(singmom==1)  ///
			  origin(time bday25) exit(time bday30) time0(datebeg) 

		//SES main effects
		streg ib2.womedu2 ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels 
		*coefplot, eform xline(1, lp(solid)) drop(*.proximity *.period *.region _cons) baselevels ///
			  scheme(white_piyg) msize(vlarge) saving(95_25to29mainefx, replace)
			  *if(@at!=4 & @at!=8 & @at!=12 & @at!=16) 	  
		  
		//edu#income
		streg ib2.womedu2#ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels 
		  
	//30 to 34 
	
		//stset
		stset monthyr if inclu==1, id(ID_DEMO_C) failure(singmom==1)  ///
			  origin(time bday30) exit(time bday35) time0(datebeg) 

		//SES main effects
		streg ib2.womedu2 ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels 
		*coefplot, eform xline(1, lp(solid)) drop(*.proximity *.period *.region _cons) baselevels ///
			  scheme(white_piyg) msize(vlarge) saving(95_30to34mainefx, replace)
			  *if(@at!=4 & @at!=8 & @at!=12 & @at!=16) 	  
		  
		//edu#income
		streg ib2.womedu2#ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels 
	  
		  
	//35+
	
		//stset
		stset monthyr if inclu==1, id(ID_DEMO_C) failure(singmom==1)  ///
			  origin(time bday35) exit(time bday49) time0(datebeg) 
		//scale(12)
			  
		//other measures
		sts graph 
		sts graph, hazard
		
		//who had a failure and who did not (do not save dataset!)
		tab womedu2 nobth if firstobs == 1, m row
		bysort ID_DEMO_C: egen fail = max(_d)
		drop if fail == .
		tab womedu2 fail if firstobs == 1, row
		

		//SES main effects
		streg ib2.womedu2 ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels 
		*coefplot, eform xline(1, lp(solid)) drop(*.proximity *.period *.region _cons) baselevels ///
			  scheme(white_piyg) msize(vlarge) saving(05_35to50mainefx, replace)
			  *if(@at!=4 & @at!=8 & @at!=12 & @at!=16) 	  
		  
		//edu#income
		streg ib2.womedu2##ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels 
		streg ib2.womedu2#ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels   //for graphing  
		
		
****************************************************
**# Bookmark #3 Robustness checks
****************************************************

//robustness check: trying other cutoffs 

	//new age grp
	recode agemonthyr (25/27 = 1 "25-27") (28/30 = 2 "28-30") (31/33 = 3 "31-33") ///
			  (34/36 = 4 "34-36") (37/39 = 5 "37-39") (40/42 = 6 "40-42") ///
			  (43/max = 7 "43+"), gen(agegrp4)
	

	//stset x2
	stset monthyr if inclu==1 & region!=99, id(ID_DEMO_C) failure(singmom==1) /// stset 
			       origin(time bday25) exit(time bday49) time0(datebeg) 
	capture drop newtime3
	stsplit newtime3, at(0 3 6 9 12 15)    //
	capture drop time*
	tab newtime3, gen(time)
	stset monthyr if inclu==1 & region!=99, id(ID_DEMO_C) failure(singmom==1) /// stset 
			      origin(time bday25) exit(time bday49) time0(datebeg) 
				      
	//multivariate 
	streg ib3.agegrp4#ib2.womedu2 i.proximity i.period i.region, d(e) baselevels  //age#education
	streg ib3.agegrp4#ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels  //age#income


		
//robustness check: excluding non Belgians
	
	//describing non-Belgian born 
	stset monthyr if inclu==1, id(ID_DEMO_C) failure(singmom==1)  ///
	      origin(time bday25) exit(time bday49) time0(datebeg) 
		
	capture drop sample_inclu 
	bysort ID_DEMO_C (monthyr): egen sample_inclu = total(_st)   //counts the number of observations per individual
	capture drop firstobs 
	bysort ID_DEMO_C (monthyr): gen firstobs = [_n]==1 & sample_inclu>0      
	 
	destring bthcountry, gen(bthcountrynum)
	
	recode bthcountrynum (150 = 1 "BE") (103/104 = 2 "Neighboring") (111/113 = 2) (129 = 2) ///
	       (101/102 = 3 "Other Europe") (105/106 = 3) (108/110 = 3) (114/128 = 3) ///
	       (130/149 = 3) (151/180 = 3) (107 = 4 "Asia") (201/283 = 4) ///
	       (301/349 = 5 "SS Africa") (355 = 5) (358/364 = 5) (366/387 = 5) (389/397 = 5) ///
	       (351/354 = 6 "North Africa") (356/357 = 6) (365 = 6) (388 = 6) (398/399 = 6) ///
	       (401/402 = 7 "North America") (485 = 7) (495 = 7) (498 = 7) ///
	       (403/484 = 8 "Latin America & Carribean") (486/494 = 8) (496/497 = 8) (499/583 = 8) ///
	       (602/692 = 9 "Oceania"), gen(bthcountrygrp)
		recode bthcountrygrp (9/999 = 98)
		
	tab region if firstobs==1
	tab bthcountrygrp if region==98 & firstobs==1   //individual observations not Belgian born
	sum agemonthyr if sm2==1
	sum agemonthyr if sm2==1 & region!=98 & region!=99
	sum agemonthyr if sm2==1 & region==98
		
	tab agegrp3 if firstobs==1 //age 1st observed 
	tab agegrp3 if _st==1 //ages observed 
		
	//who are the foreign born single moms?
	tab sm2 region
	tab bthcountrygrp if bthcountrygrp!=1 & sm2==1   
	//comparing BE and nonBE
	tab agegrp3 if bthcountrygrp!=1 & sm2==1  
	sum agemonthyr if bthcountrygrp!=1 & sm2==1  
	tab agegrp3 if bthcountrygrp==1 & sm2==1  
	sum agemonthyr if bthcountrygrp==1 & sm2==1 
		
		   		       
	//stset 2x 
	stset monthyr if inclu==1 & region!=98 & region!=99, id(ID_DEMO_C) failure(singmom==1) /// stset 
	                       origin(time bday25) exit(time bday49) time0(datebeg) 
	capture drop newtime2
	stsplit newtime2, at(0 5 10 15) 
	capture drop time*
	tab newtime2, gen(time)
	stset monthyr if inclu==1 & region!=98 & region!=99, id(ID_DEMO_C) failure(singmom==1) /// stset 
	                       origin(time bday25) exit(time bday49) time0(datebeg) 
		
	//multivariate 
	streg ib2.womedu2 i.proximity i.period i.region, d(e) baselevels  //education with controls 
	streg ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels //income with controls 
	streg ib2.womedu2 ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels //edu, income with controls 
	streg ib2.agegrp3#ib2.womedu2 i.proximity i.period i.region, d(e) baselevels  //age#education
	streg ib2.agegrp3#ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels  //age#income

	//older women
	stset monthyr if inclu==1 & region!=98 & region!=99, id(ID_DEMO_C) failure(singmom==1)  ///
		  origin(time bday35) exit(time bday49) time0(datebeg) 
	streg ib2.womedu2 ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels 
	streg ib2.womedu2##ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels 
	streg ib2.womedu2#ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels   //for graphing  
		
		
//robustness check: excluding long-term illness -  144,230  subjects

	stset monthyr if inclu==1 & longtermill!=2, id(ID_DEMO_C) failure(singmom==1) ///
	      origin(time bday35) exit(time bday49) time0(datebeg) 
	      //scale(12)
	streg ib2.womedu2 ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels 
	*coefplot, eform xline(1, lp(solid)) drop(*.proximity *.period *.region _cons) baselevels ///
			  scheme(white_piyg) msize(vlarge) saving(05_35to50mainefx_noill, replace)
	streg ib2.womedu2#ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels 

	
/*robustness check: from 2000 to 2015 (for income)

	stset monthyr if inclu==1 & yr>1999, id(ID_DEMO_C) failure(singmom==1) origin(time bday35) exit(time bday49) time0(datebeg) scale(12)
	streg ib2.womedu2 ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels 
	coefplot, eform xline(1, lp(solid)) drop(*.proximity *.period *.region _cons) baselevels ///
			  scheme(white_piyg) msize(vlarge) saving(00_35to50mainefx, replace)
	streg ib2.womedu2#ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels 
	
//robustness check: from 2005 to 2015 (for income)

	stset monthyr if inclu==1 & yr>2004, id(ID_DEMO_C) failure(singmom==1) origin(time bday35) exit(time bday49) time0(datebeg) scale(12)
	streg ib2.womedu2 ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels 
	coefplot, eform xline(1, lp(solid)) drop(*.proximity *.period *.region _cons) baselevels ///
			  scheme(white_piyg) msize(vlarge) saving(05_35to50mainefx, replace)
	streg ib2.womedu2#ib3.wominc2_less1 i.proximity i.period i.region, d(e) baselevels */


//robustness check: competing risks vs getting into partnership 
	
	/*competing with getting into a relationship
	
		//stset single
		stset monthyr if inclu3==1, id(ID_DEMO_C) failure(singmom==1) origin(time bday35) exit(time bday49) time0(datebeg) scale(12)  
		
		//tag for partnered 
		
		stcrreg ib2.womedu2 ib3.wominc2_less1 i.proximity i.period i.region, compete(partstat==1) baselevels 
		coefplot, eform xline(1, lp(solid)) drop(*.proximity *.period *.region _cons) baselevels ///
			  scheme(white_piyg) msize(vlarge) saving(95_35to50mainefx_CR1, replace)
		stcrreg ib2.womedu2#ib3.wominc2_less1 i.proximity i.period i.region, compete(partstat==1) baselevels */
	
	//competing with child in partner
	
		//stset all periods - sing/partnered
		stset monthyr if inclu3==1, id(ID_DEMO_C) failure(singmom==1) origin(time bday35) exit(time bday49) time0(datebeg) 
	
		//competing with birth while partnered
		stcrreg ib2.womedu2 ib3.wominc2_less1 i.proximity i.period i.region, compete(singmom==0) baselevels 
		*coefplot, eform xline(1, lp(solid)) drop(*.proximity *.period *.region _cons) baselevels ///
				  scheme(white_piyg) msize(vlarge) saving(95_35to50mainefx_CR2, replace)
		stcrreg ib2.womedu2#ib3.wominc2_less1 i.proximity i.period i.region, compete(singmom==0) baselevels 
	
	

	
	
	
	
