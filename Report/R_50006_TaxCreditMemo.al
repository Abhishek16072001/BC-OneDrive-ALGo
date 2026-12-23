report 50006 "Tax Credit Memo"
{
    Caption = 'Tax Credit Memo Report';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = 'Report Layout/TaxCreditMemo.rdl';

    dataset
    {
        dataitem(CreditMemo; "Sales Cr.Memo Header")
        {
            RequestFilterFields = "No.";

            column(Logo; CompInfo.Picture) { }
            column(CompName; CompInfo.Name) { }
            column(CompText; CompText) { }
            column(TaxIDText; TaxIDText) { }
            column(BankText; BankText) { }
            column(DocNo; "No.") { }
            column(PostDate; FormatDate("Posting Date")) { }
            column(PONo; "External Document No.") { }
            column(OrderNo; SaleInvHdr."Order No.") { }
            column(CustNo; "Sell-to Customer No.") { }
            column(Terms; PaymentTerms.Description) { }
            column(DueDate; FormatDate("Due Date")) { }
            column(SalesPersonName; SalesPerson.Name) { }
            column(ShipDate; FormatDate("Shipment Date")) { }
            column(ShipVia; Location.Name) { }
            column(ContactName; "Sell-to Contact") { }
            column(ContactNo; ContactNo) { }
            column(BillAttn; BillAttn) { }
            column(BillName; "Bill-to Name") { }
            column(BillText; BillText) { }
            column(ShipName; ShipName) { }
            column(ShipText; ShipText) { }
            column(IRN; "IRN Hash") { }
            column(QRCode; "QR Code") { }
            column(SpecialInstr; SpecialInstr) { }
            column(CurrencyTxt; CurrencyTxt) { }
            column(SubTotalTxt; FormatAmt(SubTotal)) { }
            column(TaxTxt; FormatAmt(TotalTax)) { }
            column(RoundOffTxt; FormatAmt(RoundOff)) { }
            column(TotalTxt; FormatAmt(GrandTotal)) { }
            column(TotalWords; AmountInWords(GrandTotal)) { }
            column(TaxWords; AmountInWords(TotalTax)) { }
            column(PackingText; FillPackingText(CreditMemo)) { }

            dataitem(CreditMemoLine; "Sales Cr.Memo Line")
            {
                DataItemLink = "Document No." = field("No.");
                DataItemTableView = sorting("Document No.", "Line No.") where(Type = filter(<> " "));

                column(LineNoTxt; LineNoTxt) { }
                column(SortNo; SortNo) { }
                column(ItemText; "No." + NL + Description) { }
                column(HSN; "HSN/SAC Code") { }
                column(OrdQty; OrdQtyTxt) { }
                column(BackQty; BackQtyTxt) { }
                column(ShipQty; Format(Quantity)) { }
                column(CGST; FormatPct(CGSTPer)) { }
                column(SGST; FormatPct(SGSTPer)) { }
                column(IGST; FormatPct(IGSTPer)) { }
                column(UnitPrice; PriceTxt) { }
                column(Extension; ExtTxt) { }

                trigger OnAfterGetRecord() //Tyagi
                var
                    No, Child : Integer;
                    Amt, OrderedQty : Decimal;
                    Dummy: Decimal;
                begin
                    //Tyagi - 
                    if LineNos.ContainsKey("Line No.") then begin
                        No := LineNos.Get("Line No.");
                        LineNoTxt := Format(No);
                        SortNo := No * 1000;


                        Amt := NetAmount(CreditMemoLine);
                        if "Parent Item" then
                            Amt += ChildAmount(CreditMemoLine);

                        PriceTxt := FormatAmt(0);
                        if Quantity <> 0 then
                            PriceTxt := FormatAmt(Round(Amt / Quantity, GLSetup."Unit-Amount Rounding Precision"));
                        ExtTxt := FormatAmt(Amt);
                    end else begin
                        No := ParentNos.Get("Parent Item Code");
                        Child := 1;
                        if ChildCounts.ContainsKey("Parent Item Code") then
                            Child := ChildCounts.Get("Parent Item Code") + 1;
                        ChildCounts.Set("Parent Item Code", Child);
                        LineNoTxt := Format(No) + '.' + Format(Child);
                        SortNo := No * 1000 + Child;
                        PriceTxt := '';
                        ExtTxt := '';
                    end;

                    //Tyagi - order line mil jaye to ordered qty, nahi to invoiced qty
                    OrderedQty := Quantity;
                    if SalesLine.Get(SalesLine."Document Type"::Order, "Order No.", "Order Line No.") then
                        OrderedQty := SalesLine.Quantity;
                    OrdQtyTxt := Format(OrderedQty);
                    BackQtyTxt := '';
                    if OrderedQty > Quantity then
                        BackQtyTxt := Format(OrderedQty - Quantity);

                    GetGST(CreditMemoLine, 'CGST', CGSTPer, Dummy);
                    GetGST(CreditMemoLine, 'SGST', SGSTPer, Dummy);
                    if SGSTPer = 0 then
                        GetGST(CreditMemoLine, 'UTGST', SGSTPer, Dummy);
                    GetGST(CreditMemoLine, 'IGST', IGSTPer, Dummy);
                end;
            }

            trigger OnAfterGetRecord() //Tyagi
            begin
                SaleInvHdr.Reset();
                SaleInvHdr.SetRange("No.", CreditMemo."Applies-to Doc. No.");
                if SaleInvHdr.FindFirst() then;
                FillPackingText(CreditMemo);
                CalcFields("QR Code");
                GLSetup.Get();

                if not PaymentTerms.Get("Payment Terms Code") then
                    Clear(PaymentTerms);
                if not SalesPerson.Get("Salesperson Code") then
                    Clear(SalesPerson);
                if not Location.Get("Location Code") then
                    Clear(Location);

                CurrencyTxt := "Currency Code";
                if CurrencyTxt = '' then
                    CurrencyTxt := GLSetup."LCY Code";

                FillLineNos();
                FillAddresses();
                FillOtherInfo();
                CalcTotals();
            end;
        }
    }

    trigger OnPreReport() //Tyagi
    begin
        CompInfo.Get();
        CompInfo.CalcFields(Picture);
        NL[1] := 10;

        CompText := '';
        AddLine(CompText, CompInfo.Address);
        AddLine(CompText, CompInfo."Address 2");
        AddLine(CompText, CompInfo.City + ' ' + CompInfo."Post Code");

        TaxIDText := ': ' + CompInfo."GST Registration No." + NL + ': ' + CompInfo."Registration No." + NL +
            ': ' + CompInfo."P.A.N. No." + NL + ': ' + CompInfo."Phone No.";

        BankText := ': ' + CompInfo.Name + NL + ': ' + CompInfo."Bank Name" + NL + ': ' + CompInfo."Bank Account No." + NL +
            ': ' + CompInfo."SWIFT Code" + NL + ': ' + CompInfo."Bank Branch No.";
    end;

    var
        PackingText: Text;
        SaleInvHdr: Record "Sales Invoice Header";
        CompInfo: Record "Company Information";
        GLSetup: Record "General Ledger Setup";
        PaymentTerms: Record "Payment Terms";
        SalesPerson: Record "Salesperson/Purchaser";
        Location: Record Location;
        SalesLine: Record "Sales Line";
        CompText, TaxIDText, BankText, BillAttn, BillText, ShipName, ShipText : Text;
        ContactNo, SpecialInstr, CurrencyTxt : Text;
        LineNoTxt, OrdQtyTxt, BackQtyTxt, PriceTxt, ExtTxt : Text;
        NL: Text[1];
        SrNo, SortNo : Integer;
        CGSTPer, SGSTPer, IGSTPer : Decimal;
        SubTotal, TotalTax, RoundOff, GrandTotal : Decimal;
        ParentNos, ChildCounts : Dictionary of [Code[20], Integer];
        LineNos: Dictionary of [Integer, Integer];

    //Tyagi - parent/normal lines ko 1, 2, 3 number
    local procedure FillLineNos()
    var
        Line: Record "Sales Cr.Memo Line";
    begin
        Clear(ParentNos);
        Clear(ChildCounts);
        Clear(LineNos);
        SrNo := 0;

        Line.SetRange("Document No.", CreditMemo."No.");
        Line.SetFilter(Type, '<>%1', Line.Type::" ");

        Line.SetRange("Parent Item", true);
        if Line.FindSet() then
            repeat
                ParentNos.Set(Line."No.", 0);
            until Line.Next() = 0;

        Line.SetRange("Parent Item");
        if Line.FindSet() then
            repeat
                if not ParentNos.ContainsKey(Line."Parent Item Code") then begin
                    SrNo += 1;
                    LineNos.Add(Line."Line No.", SrNo);
                    if Line."Parent Item" then
                        if ParentNos.Get(Line."No.") = 0 then
                            ParentNos.Set(Line."No.", SrNo);
                end;
            until Line.Next() = 0;
    end;

    local procedure FillPackingText(Header: Record "Sales Cr.Memo Header"): Text
    var
        CommentLine: Record "Sales Comment Line";
    begin
        PackingText := '';
        CommentLine.SetRange("Document Type", CommentLine."Document Type"::"Credit Memo");
        CommentLine.SetRange("No.", Header."No.");
        CommentLine.SetRange("Document Line No.", 0);
        if CommentLine.FindSet() then
            repeat
                PackingText += CommentLine.Comment;
            until CommentLine.Next() = 0;
        exit(PackingText);
    end;


    local procedure NetAmount(Line: Record "Sales Cr.Memo Line"): Decimal //Tyagi
    begin
        exit(Line."Line Amount" - Line."Inv. Discount Amount");
    end;

    local procedure ChildAmount(ParentLine: Record "Sales Cr.Memo Line"): Decimal //Tyagi
    var
        ChildLine: Record "Sales Cr.Memo Line";
        Total: Decimal;
    begin
        ChildLine.SetRange("Document No.", ParentLine."Document No.");
        ChildLine.SetRange("Parent Item Code", ParentLine."No.");
        if ChildLine.FindSet() then
            repeat
                Total += NetAmount(ChildLine);
            until ChildLine.Next() = 0;
        exit(Total);
    end;

    local procedure FillAddresses() //Tyagi
    begin
        BillAttn := '';
        if CreditMemo."Bill-to Contact" <> '' then
            BillAttn := 'Attn: ' + CreditMemo."Bill-to Contact";

        BillText := '';
        AddLine(BillText, CreditMemo."Bill-to Address");
        AddLine(BillText, CreditMemo."Bill-to Address 2");
        AddLine(BillText, CreditMemo."Bill-to City" + ' ' + CreditMemo."Bill-to Post Code" + ' ' + CreditMemo."Bill-to County" + ' ' + CountryName(CreditMemo."Bill-to Country/Region Code"));
        AddLine(BillText, 'State Code : ' + StateCode(CreditMemo."GST Bill-to State Code"));
        AddLine(BillText, 'GSTIN : ' + CreditMemo."Customer GST Reg. No.");

        //Tyagi - Ship-to Code blank ho to Bill-to wala hi
        if CreditMemo."Ship-to Code" = '' then begin
            ShipName := CreditMemo."Bill-to Name";
            ShipText := BillText;
        end else begin
            ShipName := CreditMemo."Ship-to Name";
            ShipText := '';
            AddLine(ShipText, CreditMemo."Ship-to Address");
            AddLine(ShipText, CreditMemo."Ship-to Address 2");
            AddLine(ShipText, CreditMemo."Ship-to City" + ' ' + CreditMemo."Ship-to Post Code" + ' ' + CreditMemo."Ship-to County" + ' ' + CountryName(CreditMemo."Ship-to Country/Region Code"));
            AddLine(ShipText, 'State Code : ' + StateCode(CreditMemo."GST Ship-to State Code"));
            AddLine(ShipText, 'GSTIN : ' + CreditMemo."Ship-to GST Reg. No.");
        end;
    end;

    local procedure FillOtherInfo() //Tyagi
    var
        Contact: Record Contact;
        CommentLine: Record "Sales Comment Line";
    begin
        ContactNo := '';
        if Contact.Get(CreditMemo."Sell-to Contact No.") then
            ContactNo := Contact."Mobile Phone No.";

        SpecialInstr := '';
        CommentLine.SetRange("Document Type", CommentLine."Document Type"::"Posted Invoice");
        CommentLine.SetRange("No.", CreditMemo."No.");
        CommentLine.SetRange("Document Line No.", 0);
        if CommentLine.FindSet() then
            repeat
                AddLine(SpecialInstr, CommentLine.Comment);
            until CommentLine.Next() = 0;
    end;

    local procedure CalcTotals() //Tyagi
    var
        Line: Record "Sales Cr.Memo Line";
        Per, Amt : Decimal;
        Component: Text;
        Components: List of [Text];
    begin
        SubTotal := 0;
        TotalTax := 0;
        Components.AddRange('CGST', 'SGST', 'UTGST', 'IGST');

        Line.SetRange("Document No.", CreditMemo."No.");
        Line.SetFilter(Type, '<>%1', Line.Type::" ");
        if Line.FindSet() then
            repeat
                SubTotal += NetAmount(Line);
                foreach Component in Components do begin
                    GetGST(Line, Component, Per, Amt);
                    TotalTax += Amt;
                end;
            until Line.Next() = 0;

        RoundOff := 0;
        GrandTotal := SubTotal + TotalTax + RoundOff;
    end;

    local procedure GetGST(Line: Record "Sales Cr.Memo Line"; ComponentName: Text; var Per: Decimal; var Amt: Decimal) //Tyagi
    var
        TaxComponent: Record "Tax Component";
        TaxValue: Record "Tax Transaction Value";
    begin
        Per := 0;
        Amt := 0;
        TaxComponent.SetRange("Tax Type", 'GST');
        TaxComponent.SetRange(Name, ComponentName);
        if not TaxComponent.FindFirst() then
            exit;

        TaxValue.SetRange("Tax Record ID", Line.RecordId());
        TaxValue.SetRange("Tax Type", 'GST');
        TaxValue.SetRange("Value Type", TaxValue."Value Type"::COMPONENT);
        TaxValue.SetRange("Value ID", TaxComponent.ID);
        if TaxValue.FindFirst() then begin
            Per := TaxValue.Percent;
            Amt := TaxValue.Amount;
        end;
    end;

    local procedure StateCode(StateNo: Code[10]): Text
    var
        State: Record State;
    begin
        if State.Get(StateNo) then
            exit(State."State Code (GST Reg. No.)");
    end;

    local procedure CountryName(CountryCode: Code[10]): Text
    var
        Country: Record "Country/Region";
    begin
        if Country.Get(CountryCode) then
            exit(Country.Name);
    end;

    local procedure AddLine(var FullText: Text; NewLine: Text)
    begin
        if DelChr(NewLine, '=', ' ') = '' then
            exit;
        if FullText <> '' then
            FullText += NL;
        FullText += NewLine;
    end;

    local procedure FormatDate(D: Date): Text
    begin
        exit(UpperCase(Format(D, 0, '<Day,2>-<Month Text,3>-<Year,2>')));
    end;

    local procedure FormatAmt(Amt: Decimal): Text
    begin
        exit(Format(Amt, 0, '<Precision,2:2><Standard Format,2>'));
    end;

    local procedure FormatPct(Pct: Decimal): Text
    begin
        exit(Format(Pct, 0, '<Precision,1:1><Standard Format,2>'));
    end;

    local procedure AmountInWords(Amt: Decimal): Text //Tyagi
    var
        Rupee: Integer;
        Paisa: Integer;
        Words: Text;
    begin
        Amt := Round(Amt, 0.01);
        Rupee := Round(Amt, 1, '<');
        Paisa := Round((Amt - Rupee) * 100, 1);
        Words := 'Rupee ' + NumberWords(Rupee);
        if Rupee = 0 then
            Words := 'Rupee Zero';
        if Paisa > 0 then
            Words += ' And ' + NumberWords(Paisa);
        exit(Words);
    end;

    local procedure NumberWords(N: Integer): Text //Tyagi
    var
        Ones: List of [Text];
        Tens: List of [Text];
    begin
        Ones := 'One,Two,Three,Four,Five,Six,Seven,Eight,Nine,Ten,Eleven,Twelve,Thirteen,Fourteen,Fifteen,Sixteen,Seventeen,Eighteen,Nineteen'.Split(',');
        Tens := 'Twenty,Thirty,Forty,Fifty,Sixty,Seventy,Eighty,Ninety'.Split(',');

        if N = 0 then
            exit('');

        if N >= 10000000 then
            exit(DelChr(NumberWords(N div 10000000) + ' Crore ' + NumberWords(N mod 10000000), '>', ' '));
        if N >= 100000 then
            exit(DelChr(NumberWords(N div 100000) + ' Lakh ' + NumberWords(N mod 100000), '>', ' '));
        if N >= 1000 then
            exit(DelChr(NumberWords(N div 1000) + ' Thousand ' + NumberWords(N mod 1000), '>', ' '));
        if N >= 100 then
            exit(DelChr(NumberWords(N div 100) + ' Hundred ' + NumberWords(N mod 100), '>', ' '));
        if N >= 20 then
            exit(DelChr(Tens.Get(N div 10 - 1) + ' ' + NumberWords(N mod 10), '>', ' '));
        exit(Ones.Get(N));
    end;
}
