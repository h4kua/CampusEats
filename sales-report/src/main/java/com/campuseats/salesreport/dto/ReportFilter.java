package com.campuseats.salesreport.dto;

import org.springframework.format.annotation.DateTimeFormat;
import java.time.LocalDate;

public class ReportFilter {

    @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
    private LocalDate startDate;

    @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
    private LocalDate endDate;

    public ReportFilter() {
        this.endDate   = LocalDate.now();
        this.startDate = endDate.minusDays(29);
    }

    public LocalDate getStartDate() { return startDate; }
    public void setStartDate(LocalDate startDate) { this.startDate = startDate; }

    public LocalDate getEndDate() { return endDate; }
    public void setEndDate(LocalDate endDate) { this.endDate = endDate; }
}
