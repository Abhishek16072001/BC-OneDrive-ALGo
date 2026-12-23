report 50011 "Service Order Acknowledgement"
{
    Caption = 'Service Order Acknowledgement';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = 'Report Layout/ServiceOrderAck.rdl';

    dataset
    {
        dataitem(ServiceHeader; "Service Header")
        {
            DataItemTableView = where("Document Type" = const(Order));
            RequestFilterFields = "No.";

            column(CompPicture; CompInfo.Picture) { }
            column(CompName; CompInfo.Name) { }
            column(CompDetails; CompDetails) { }
            column(OrderNo; "No.") { }
            column(BillToAcc; "Bill-to Customer No.") { }
            column(ShipToAcc; "Customer No.") { }
            column(OrderDate; FormatDate("Order Date")) { }
            column(PONo; "Your Reference") { }
            column(SalesPersonName; SalesPerson.Name) { }
            column(PaymentTerms; "Payment Terms Code") { }
            column(FreightTerms; ShipMethod.Description) { }
            column(Incoterms; ShipMethod.Description) { }
            column(Carrier; ShippingAgent.Name) { }
            column(CurrencyCode; CurrCode) { }
            column(OrderType; "Service Order Type") { }
            column(QuoteNo; "Quote No.") { }
            column(BillToName; "Bill-to Name") { }
            column(BillToAddr; BillToAddr) { }
            column(ShipToName; "Ship-to Name") { }
            column(ShipToAddr; ShipToAddr) { }
            column(PackingText; PackingText) { }
            column(TaxNames; TaxNames) { }
            column(TaxPercents; TaxPercents) { }
            column(TaxAmounts; TaxAmounts) { }
            column(OrderTotal; FormatAmt(OrderTotal)) { }

            dataitem(ServiceLine; "Service Line")
            {
                DataItemLinkReference = ServiceHeader;
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Document Type", "Document No.", "Line No.") where(Type = filter(<> " "));

                column(LineNoTxt; LineNoTxt) { }
                column(SortNo; SortNo) { }
                column(DescTxt; DescTxt) { }
                column(ReqDate; FormatDate("Needed by Date")) { }
                column(SchDate; FormatDate("Planned Delivery Date")) { }
                column(Qty; Format(Quantity)) { }
                column(UOM; "Unit of Measure Code") { }
                column(UnitPrice; PriceTxt) { }
                column(LineTotal; TotalTxt) { }

                trigger OnAfterGetRecord()
                var
                    Item: Record Item;
                    CommentLine: Record "Service Comment Line";
                    No: Integer;
                    Amt: Decimal;
                begin
                    //Tyagi - number 1, 2, 3, 4 (child bhi apne parent ke neeche, aage ka number)
                    No := LineNos.Get("Line No.");
                    LineNoTxt := Format(No);
                    SortNo := No;

                    if ChildLines.Contains("Line No.") then begin
                        PriceTxt := '';
                        TotalTxt := '';
                    end else begin
                        Amt := NetAmount(ServiceLine);
                        if "Parent Item" then
                            Amt += ChildAmount(ServiceLine);

                        PriceTxt := FormatAmt(0);
                        if Quantity <> 0 then
                            PriceTxt := FormatAmt(Round(Amt / Quantity, GLSetup."Unit-Amount Rounding Precision"));
                        TotalTxt := FormatAmt(Amt);
                    end;

                    DescTxt := Description;
                    if Type = Type::Item then
                        if Item.Get("No.") then
                            if Item.Type = Item.Type::Inventory then
                                DescTxt := "No." + '   ' + Description;

                    DescTxt := WrapText(DescTxt);

                    //Tyagi - remarks Service Item Line ke comments se, ek hi baar
                    if ("Service Item Line No." <> 0) and (not DoneItemLines.Contains("Service Item Line No.")) then begin
                        DoneItemLines.Add("Service Item Line No.");
                        SetCommentFilter(CommentLine, "Document No.", "Service Item Line No.");
                        if CommentLine.FindSet() then begin
                            AddTextLine(DescTxt, 'Remarks :');
                            repeat
                                AddTextLine(DescTxt, WrapText(CommentLine.Comment));
                            until CommentLine.Next() = 0;
                            AddTextLine(DescTxt, ' ');//for space
                        end;
                    end;

                    UsedRows += CountRows(DescTxt);
                end;
            }

            dataitem(Filler; Integer)
            {
                DataItemTableView = sorting(Number);

                column(FillerNo; Number) { }

                trigger OnPreDataItem()
                begin
                    if UsedRows < 22 then
                        SetRange(Number, 1, 22 - UsedRows)
                    else
                        CurrReport.Break();
                end;
            }

            trigger OnAfterGetRecord()
            begin
                UsedRows := 0;
                Clear(DoneItemLines);
                GLSetup.Get();
                FillLineNos();

                if not ShippingAgent.Get("Shipping Agent Code") then
                    Clear(ShippingAgent);
                if not SalesPerson.Get("Salesperson Code") then
                    Clear(SalesPerson);
                if not ShipMethod.Get("Shipment Method Code") then
                    Clear(ShipMethod);

                CurrCode := "Currency Code";
                if CurrCode = '' then
                    CurrCode := GLSetup."LCY Code";

                BillToAddr := MakeAddress("Bill-to Address", "Bill-to Address 2", "Bill-to City", "Bill-to County",
                    "GST Bill-to State Code", "Bill-to Post Code", "Bill-to Country/Region Code");
                AddTextLine(BillToAddr, 'GSTIN : ' + "Customer GST Reg. No.");

                if "Ship-to Code" = '' then begin
                    ShipToAddr := MakeAddress("Ship-to Address", "Ship-to Address 2", "Ship-to City", "Ship-to County",
                        "GST Bill-to State Code", "Ship-to Post Code", "Ship-to Country/Region Code");
                    AddTextLine(ShipToAddr, 'GSTIN : ' + "Customer GST Reg. No.");
                end else begin
                    ShipToAddr := MakeAddress("Ship-to Address", "Ship-to Address 2", "Ship-to City", "Ship-to County",
                        "GST Ship-to State Code", "Ship-to Post Code", "Ship-to Country/Region Code");
                    AddTextLine(ShipToAddr, 'GSTIN : ' + "Ship-to GST Reg. No.");
                end;

                FillPackingText(ServiceHeader);
                FillTotals(ServiceHeader);
            end;
        }
    }

    trigger OnPreReport()
    var
        StateRec: Record State;
        Country: Record "Country/Region";
    begin
        CompInfo.Get();
        CompInfo.CalcFields(Picture);
        if not StateRec.Get(CompInfo."State Code") then
            Clear(StateRec);
        if not Country.Get(CompInfo."Country/Region Code") then
            Clear(Country);

        AddTextLine(CompDetails, CompInfo.Address);
        AddTextLine(CompDetails, CompInfo."Address 2");
        AddTextLine(CompDetails, CompInfo.City + ', ' + StateRec.Description + ' ' + CompInfo."Post Code" + ' ' + Country.Name);
        AddTextLine(CompDetails, 'GSTIN:' + CompInfo."GST Registration No.");
        AddTextLine(CompDetails, 'Email: ' + CompInfo."E-Mail");
        AddTextLine(CompDetails, 'Phone:' + CompInfo."Phone No.");
    end;

    var
        ShippingAgent: Record "Shipping Agent";
        ShipMethod: Record "Shipment Method";
        CompInfo: Record "Company Information";
        GLSetup: Record "General Ledger Setup";
        SalesPerson: Record "Salesperson/Purchaser";
        CompDetails, BillToAddr, ShipToAddr, PackingText : Text;
        TaxNames, TaxPercents, TaxAmounts : Text;
        LineNoTxt, DescTxt, PriceTxt, TotalTxt : Text;
        CurrCode: Code[10];
        OrderTotal: Decimal;
        SrNo, SortNo, UsedRows : Integer;
        ParentCodes: List of [Code[20]];
        ChildLines: List of [Integer];
        DoneItemLines: List of [Integer];
        LineNos: Dictionary of [Integer, Integer];

    //Tyagi - display number: parent, uske child, phir agli line (1, 2, 3, 4...)
    local procedure FillLineNos()
    var
        Line: Record "Service Line";
        Child: Record "Service Line";
    begin
        Clear(ParentCodes);
        Clear(ChildLines);
        Clear(LineNos);
        SrNo := 0;

        Line.SetRange("Document Type", ServiceHeader."Document Type");
        Line.SetRange("Document No.", ServiceHeader."No.");
        Line.SetFilter(Type, '<>%1', Line.Type::" ");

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
                    SrNo += 1;
                    LineNos.Add(Line."Line No.", SrNo);

                    if Line."Parent Item" then begin
                        Child.CopyFilters(Line);
                        Child.SetRange("Parent Item");
                        Child.SetRange("Parent Item Code", Line."No.");
                        if Child.FindSet() then
                            repeat
                                if not LineNos.ContainsKey(Child."Line No.") then begin
                                    SrNo += 1;
                                    LineNos.Add(Child."Line No.", SrNo);
                                    ChildLines.Add(Child."Line No.");
                                end;
                            until Child.Next() = 0;
                    end;
                end;
            until Line.Next() = 0;
    end;

    local procedure NetAmount(Line: Record "Service Line"): Decimal //Tyagi
    begin
        exit(Line."Line Amount" - Line."Inv. Discount Amount");
    end;

    local procedure ChildAmount(ParentLine: Record "Service Line"): Decimal //Tyagi
    var
        ChildLine: Record "Service Line";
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

    //Tyagi - footer ke tax aur order total
    local procedure FillTotals(Header: Record "Service Header")
    var
        Line: Record "Service Line";
        TaxValue: Record "Tax Transaction Value";
        TaxComponent: Record "Tax Component";
        TaxAmt: Dictionary of [Text, Decimal];
        TaxPct: Dictionary of [Text, Decimal];
        TaxName: Text;
        Amt: Decimal;
    begin
        OrderTotal := 0;
        TaxNames := '';
        TaxPercents := '';
        TaxAmounts := '';

        Line.SetRange("Document Type", Header."Document Type");
        Line.SetRange("Document No.", Header."No.");
        Line.SetFilter(Type, '<>%1', Line.Type::" ");
        if Line.FindSet() then
            repeat
                OrderTotal += NetAmount(Line);

                TaxValue.SetRange("Tax Record ID", Line.RecordId);
                TaxValue.SetRange("Tax Type", 'GST');
                TaxValue.SetRange("Value Type", TaxValue."Value Type"::COMPONENT);
                TaxValue.SetFilter(Percent, '<>%1', 0);
                if TaxValue.FindSet() then
                    repeat
                        TaxComponent.Get(TaxValue."Tax Type", TaxValue."Value ID");
                        TaxName := 'Sales ' + TaxComponent.Name + ' ' + Format(TaxValue.Percent) + '% Output';
                        Amt := Round(TaxValue.Amount);
                        OrderTotal += Amt;
                        if TaxAmt.ContainsKey(TaxName) then
                            TaxAmt.Set(TaxName, TaxAmt.Get(TaxName) + Amt)
                        else begin
                            TaxAmt.Add(TaxName, Amt);
                            TaxPct.Add(TaxName, TaxValue.Percent);
                        end;
                    until TaxValue.Next() = 0;
            until Line.Next() = 0;

        foreach TaxName in TaxAmt.Keys() do begin
            AddTextLine(TaxNames, TaxName);
            AddTextLine(TaxPercents, FormatAmt(TaxPct.Get(TaxName)) + '%');
            AddTextLine(TaxAmounts, FormatAmt(TaxAmt.Get(TaxName)));
        end;
    end;

    //Tyagi - Table Line No. 0 = header, warna Service Item Line
    local procedure SetCommentFilter(var CommentLine: Record "Service Comment Line"; DocNo: Code[20]; TableLineNo: Integer)
    begin
        CommentLine.SetRange("Table Name", CommentLine."Table Name"::"Service Header");
        CommentLine.SetRange("Table Subtype", 1); // 1 = Order
        CommentLine.SetRange("No.", DocNo);
        CommentLine.SetRange(Type, CommentLine.Type::General);
        CommentLine.SetRange("Table Line No.", TableLineNo);
    end;

    local procedure FillPackingText(Header: Record "Service Header")
    var
        CommentLine: Record "Service Comment Line";
    begin
        PackingText := '';
        SetCommentFilter(CommentLine, Header."No.", 0);
        if CommentLine.FindSet() then
            repeat
                AddTextLine(PackingText, CommentLine.Comment);
            until CommentLine.Next() = 0;
    end;

    //Tyagi - length logic: 55 characters ke baad next line, space par todta hai
    local procedure WrapText(FullText: Text) Result: Text
    var
        CutAt: Integer;
    begin
        while StrLen(FullText) > 55 do begin
            CutAt := 56;
            while (CutAt > 1) and (CopyStr(FullText, CutAt, 1) <> ' ') do
                CutAt -= 1;
            if CutAt = 1 then
                CutAt := 56;
            AddTextLine(Result, CopyStr(FullText, 1, CutAt - 1));
            FullText := DelChr(CopyStr(FullText, CutAt), '<', ' ');
        end;
        AddTextLine(Result, FullText);
    end;

    local procedure CountRows(FullText: Text): Integer
    var
        LF: Char;
    begin
        LF := 10;
        exit(StrLen(FullText) - StrLen(DelChr(FullText, '=', Format(LF))) + 1);
    end;

    local procedure MakeAddress(Addr: Text; Addr2: Text; City: Text; County: Text; StateCode: Code[10]; PostCode: Text; CountryCode: Code[10]) Result: Text
    var
        StateRec: Record State;
        Country: Record "Country/Region";
    begin
        if not StateRec.Get(StateCode) then
            Clear(StateRec);
        AddTextLine(Result, Addr);
        AddTextLine(Result, Addr2);
        AddTextLine(Result, City);
        AddTextLine(Result, County);
        AddTextLine(Result, DelChr(StateRec.Description + ' ' + PostCode, '<>', ' '));
        if Country.Get(CountryCode) then
            AddTextLine(Result, Country.Name);
    end;

    local procedure AddTextLine(var FullText: Text; NewLine: Text)
    var
        LF: Char;
    begin
        if NewLine = '' then
            exit;
        LF := 10;
        if FullText <> '' then
            FullText += Format(LF);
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
}
