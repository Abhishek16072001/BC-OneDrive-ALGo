report 50003 "STERIS Proforma Invoice"
{
    Caption = 'Proforma Invoice Report';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = 'Report Layout/ProformaInvoice.rdl';

    dataset
    {
        dataitem("Sales Header"; "Sales Header")
        {
            DataItemTableView = where("Document Type" = const(Order));
            RequestFilterFields = "No.";

            column(Logo; CompanyInfo.Picture) { }
            column(DocNo; "Sales Header"."No.") { }
            column(OrderDate; Format("Sales Header"."Order Date", 0, '<Day,2>-<Month Text,3>-<Year,2>')) { }
            column(PONo; "Sales Header"."External Document No.") { }
            column(SalesPerson; Salesperson.Name) { }
            column(PayTerms; "Sales Header"."Payment Terms Code") { }
            column(FreightTerms; ShipMethod.Description) { }
            column(Incoterms; ShipMethod.Description) { }
            column(Carrier; ShippingAgent.Name) { }
            column(Curr; CurrCode) { }
            column(OrderType; Format("Sales Header"."Sales Order Types")) { }
            column(QuoteNo; "Sales Header"."Quote No.") { }
            column(BillAcc; "Sales Header"."Bill-to Customer No.") { }
            column(ShipAcc; "Sales Header"."Sell-to Customer No.") { }
            column(CompText; CompText) { }
            column(BankText; BankText) { }
            column(BillText; BillText) { }
            column(ShipText; ShipText) { }
            column(Packing; Packing) { }
            column(CompName; CompanyInfo.Name) { }
            column(TaxIDText; TaxIDText) { }
            column(BillName; "Sales Header"."Bill-to Name") { }
            column(ShipName; ShipName) { }
            column(TotalWords; TotalWords) { }
            column(TaxWords; TaxWords) { }
            column(TaxAmt; TaxAmt) { }
            column(OrderTotal; OrderTotal) { }

            dataitem("Sales Line"; "Sales Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Document Type", "Document No.", "Line No.") where(Type = const(Item));

                column(LineNo; LineNo) { }
                column(SortNo; SortNo) { }
                column(IsChild; IsChildInt) { }
                column(ItemText; "No." + '/' + Description) { }
                column(HSN; "HSN/SAC Code") { }
                column(ReqDate; Format("Requested Delivery Date", 0, '<Day,2>-<Month Text,3>-<Year,2>')) { }
                column(SchDate; Format("Planned Shipment Date", 0, '<Day,2>-<Month Text,3>-<Year,2>')) { }
                column(Qty; Quantity) { }
                column(UOM; "Unit of Measure Code") { }
                column(CGST; CGST) { }
                column(SGST; SGST) { }
                column(IGST; IGST) { }
                column(UnitPrice; FinalPrice) { }
                column(LineAmt; FinalAmt) { }

                trigger OnAfterGetRecord() //Tyagi
                var
                    No: Integer;
                begin
                    //Tyagi - number 1, 2, 3, 4 (child bhi apne parent ke neeche, aage ka number)
                    No := LineNos.Get("Line No.");
                    LineNo := Format(No);
                    SortNo := No;

                    IsChildInt := 0;
                    if ChildLines.Contains("Line No.") then
                        IsChildInt := 1;

                    //Tyagi - parent line par child ka amount bhi jodo
                    FinalAmt := NetAmount("Sales Line");
                    if ("Parent Item") and (IsChildInt = 0) then
                        FinalAmt += ChildAmount("Sales Line");

                    FinalPrice := 0;
                    if Quantity <> 0 then
                        FinalPrice := Round(FinalAmt / Quantity, GLSetup."Unit-Amount Rounding Precision");

                    GetGSTPercent("Sales Line");
                end;
            }

            //Tyagi - khali lines, taaki table mockup jitni lambi rahe
            dataitem(BlankLine; Integer)
            {
                DataItemTableView = sorting(Number);

                column(BlankNo; Number) { }

                trigger OnPreDataItem() //Tyagi
                begin
                    if (LineCount > 0) and (LineCount mod 9 = 0) then
                        CurrReport.Break();
                    SetRange(Number, 1, 9 - LineCount mod 9);
                end;
            }

            trigger OnAfterGetRecord() //Tyagi
            begin
                LineCount := 0;
                FillAddress();
                FillLineNos();
                if ShippingAgent.Get("Shipping Agent Code") then;
                if not Salesperson.Get("Salesperson Code") then
                    Clear(Salesperson);
                if not ShipMethod.Get("Shipment Method Code") then
                    Clear(ShipMethod);

                CurrCode := "Currency Code";
                if CurrCode = '' then
                    CurrCode := 'INR';

                //Tyagi - totals pehle nikalo
                TaxAmt := 0;
                OrderTotal := 0;
                SalesLine.SetRange("Document Type", "Document Type");
                SalesLine.SetRange("Document No.", "No.");
                SalesLine.SetRange(Type, SalesLine.Type::Item);
                if SalesLine.FindSet() then
                    repeat
                        GetGSTPercent(SalesLine);
                        LineCount += 1;
                        TaxAmt += LineTax;
                        OrderTotal += NetAmount(SalesLine) + LineTax;
                    until SalesLine.Next() = 0;
                TotalWords := AmountInWords(OrderTotal);
                TaxWords := AmountInWords(TaxAmt);

                Packing := '';
                CommentLine.SetRange("Document Type", "Document Type");
                CommentLine.SetRange("No.", "No.");
                CommentLine.SetRange("Document Line No.", 0);
                if CommentLine.FindSet() then
                    repeat
                        Packing += CommentLine.Comment + NL;
                    until CommentLine.Next() = 0;
            end;
        }
    }

    trigger OnPreReport() //Tyagi
    begin
        CompanyInfo.Get();
        GLSetup.Get();
        CompanyInfo.CalcFields(Picture);
        NL[1] := 10;
    end;

    //Tyagi - display number: parent, uske child, phir agli line (1, 2, 3, 4...)
    local procedure FillLineNos()
    var
        Line: Record "Sales Line";
        Child: Record "Sales Line";
    begin
        Clear(ParentCodes);
        Clear(ChildLines);
        Clear(LineNos);
        ParentNo := 0;

        Line.SetRange("Document Type", "Sales Header"."Document Type");
        Line.SetRange("Document No.", "Sales Header"."No.");
        Line.SetRange(Type, Line.Type::Item);

        //Tyagi - pehle parent item codes
        Line.SetRange("Parent Item", true);
        if Line.FindSet() then
            repeat
                if not ParentCodes.Contains(Line."No.") then
                    ParentCodes.Add(Line."No.");
            until Line.Next() = 0;

        Line.SetRange("Parent Item");
        if Line.FindSet() then
            repeat
                //Tyagi - child ko yahan chhodo, wo apne parent ke saath number lega
                if not ParentCodes.Contains(Line."Parent Item Code") then begin
                    ParentNo += 1;
                    LineNos.Add(Line."Line No.", ParentNo);

                    if Line."Parent Item" then begin
                        Child.CopyFilters(Line);
                        Child.SetRange("Parent Item");
                        Child.SetRange("Parent Item Code", Line."No.");
                        if Child.FindSet() then
                            repeat
                                if not LineNos.ContainsKey(Child."Line No.") then begin
                                    ParentNo += 1;
                                    LineNos.Add(Child."Line No.", ParentNo);
                                    ChildLines.Add(Child."Line No.");
                                end;
                            until Child.Next() = 0;
                    end;
                end;
            until Line.Next() = 0;
    end;

    local procedure NetAmount(Line: Record "Sales Line"): Decimal //Tyagi
    begin
        exit(Line."Line Amount" - Line."Inv. Discount Amount");
    end;

    local procedure ChildAmount(ParentLine: Record "Sales Line"): Decimal //Tyagi
    var
        ChildLine: Record "Sales Line";
        Total: Decimal;
    begin
        ChildLine.SetRange("Document Type", ParentLine."Document Type");
        ChildLine.SetRange("Document No.", ParentLine."Document No.");
        ChildLine.SetRange("Parent Item Code", ParentLine."No.");
        if ChildLine.FindSet() then
            repeat
                Total += NetAmount(ChildLine);
            until ChildLine.Next() = 0;
        exit(Total);
    end;

    local procedure GetGSTPercent(Line: Record "Sales Line") //Tyagi
    var
        TaxValue: Record "Tax Transaction Value";
    begin
        CGST := 0;
        SGST := 0;
        IGST := 0;
        LineTax := 0;

        TaxValue.SetRange("Tax Record ID", Line.RecordId);
        TaxValue.SetRange("Tax Type", 'GST');
        TaxValue.SetRange("Value Type", TaxValue."Value Type"::COMPONENT);
        TaxValue.SetFilter(Percent, '<>%1', 0);
        if TaxValue.FindSet() then
            repeat
                case TaxValue."Value ID" of
                    2:
                        CGST := TaxValue.Percent;
                    3:
                        IGST := TaxValue.Percent;
                    5, 6:
                        SGST := TaxValue.Percent;
                end;
                LineTax += TaxValue.Amount;
            until TaxValue.Next() = 0;
    end;

    local procedure FillAddress() //Tyagi
    var
        H: Record "Sales Header";
    begin
        H := "Sales Header";

        CompText := '';
        AddLine(CompText, CompanyInfo.Address);
        AddLine(CompText, CompanyInfo."Address 2");
        AddLine(CompText, CompanyInfo.City + ' ' + CompanyInfo."Post Code");

        TaxIDText := ': ' + CompanyInfo."GST Registration No." + NL + ': ' + CompanyInfo."Registration No." + NL +
            ': ' + CompanyInfo."P.A.N. No." + NL + ': ' + CompanyInfo."Phone No.";

        BankText := ': ' + CompanyInfo.Name + NL + ': ' + CompanyInfo."Bank Name" + NL + ': ' + CompanyInfo."Bank Account No." + NL +
            ': ' + CompanyInfo."SWIFT Code" + NL + ': ' + CompanyInfo."Bank Branch No.";

        BillText := '';
        AddLine(BillText, H."Bill-to Address");
        AddLine(BillText, H."Bill-to Address 2");
        AddLine(BillText, H."Bill-to City" + ' ' + H."Bill-to Post Code" + ' ' + H."Bill-to County" + ' ' + CountryName(H."Bill-to Country/Region Code"));
        AddLine(BillText, 'State Code : ' + StateCode(H."GST Bill-to State Code"));
        AddLine(BillText, 'GSTIN         : ' + H."Customer GST Reg. No.");

        //Tyagi - Ship-to Code blank ho to Bill-to wala hi
        if H."Ship-to Code" = '' then begin
            ShipName := H."Bill-to Name";
            ShipText := BillText;
        end else begin
            ShipName := H."Ship-to Name";
            ShipText := '';
            AddLine(ShipText, H."Ship-to Address");
            AddLine(ShipText, H."Ship-to Address 2");
            AddLine(ShipText, H."Ship-to City" + ' ' + H."Ship-to Post Code" + ' ' + H."Ship-to County" + ' ' + CountryName(H."Ship-to Country/Region Code"));
            AddLine(ShipText, 'State Code : ' + StateCode(H."GST Ship-to State Code"));
            AddLine(ShipText, 'GSTIN         : ' + H."Ship-to GST Reg. No.");
        end;
    end;

    local procedure AddLine(var Txt: Text; NewLine: Text) //Tyagi
    begin
        if DelChr(NewLine, '=', ' ') = '' then
            exit;
        if Txt <> '' then
            Txt += NL;
        Txt += NewLine;
    end;

    local procedure CountryName(CountryCode: Code[10]): Text //Tyagi
    var
        Country: Record "Country/Region";
    begin
        if Country.Get(CountryCode) then
            exit(Country.Name);
    end;

    local procedure StateCode(StateNo: Code[10]): Text
    var
        State: Record State;
    begin
        if State.Get(StateNo) then
            exit(State."State Code (GST Reg. No.)");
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

    var
        ShippingAgent: Record "Shipping Agent";

        CompanyInfo: Record "Company Information";
        GLSetup: Record "General Ledger Setup";
        FinalPrice, FinalAmt : Decimal;
        SalesLine: Record "Sales Line";
        Salesperson: Record "Salesperson/Purchaser";
        ShipMethod: Record "Shipment Method";
        CommentLine: Record "Sales Comment Line";
        ParentNo, LineCount, SortNo : Integer;
        ParentCodes: List of [Code[20]];
        ChildLines: List of [Integer];
        IsChildInt: Integer;
        LineNos: Dictionary of [Integer, Integer];
        TaxIDText, ShipName : Text;
        CurrCode: Code[10];
        NL: Text[1];
        CompText, BankText, BillText, ShipText, Packing : Text;
        LineNo, TotalWords, TaxWords : Text;
        CGST, SGST, IGST, LineTax, TaxAmt, OrderTotal : Decimal;
}
