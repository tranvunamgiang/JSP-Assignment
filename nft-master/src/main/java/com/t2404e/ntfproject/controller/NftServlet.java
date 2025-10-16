package com.t2404e.ntfproject.controller;

import com.t2404e.ntfproject.entity.NftEntity;
import com.t2404e.ntfproject.repository.MySqlNftRepository;
import com.t2404e.ntfproject.repository.NftRepository;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.*;

public class NftServlet extends HttpServlet {

    private final NftRepository repo = new MySqlNftRepository();
    private static final int PAGE_SIZE = 10;
    private static final SimpleDateFormat DATE_UI = new SimpleDateFormat("yyyy-MM-dd");

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        list(req, resp);
    }

    private void list(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<NftEntity> all = safeList(repo.findAll());


        Collections.sort(all, new Comparator<NftEntity>() {
            @Override public int compare(NftEntity a, NftEntity b) {
                long x = a.getId();
                long y = b.getId();
                // desc
                return Long.compare(y, x);
            }
        });

        int page = parseInt(req.getParameter("page"), 1);
        if (page < 1) page = 1;

        int total = all.size();
        int totalPages = (int) Math.ceil(total / (double) PAGE_SIZE);
        if (totalPages == 0) totalPages = 1;
        if (page > totalPages) page = totalPages;

        int from = Math.max(0, (page - 1) * PAGE_SIZE);
        int to = Math.min(total, from + PAGE_SIZE);
        List<NftEntity> pageItems = (from < to) ? all.subList(from, to) : Collections.<NftEntity>emptyList();

        req.setAttribute("nfts", pageItems);
        req.setAttribute("page", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("baseUrl", req.getContextPath() + "/nfts");

        req.getRequestDispatcher("/view/View.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String override = req.getParameter("_method");
        if (override != null) override = override.trim().toUpperCase();

        if ("DELETE".equals(override)) {
            long id = parseLong(req.getParameter("id"), 0L);
            if (id > 0) repo.delete(id);
            resp.sendRedirect(req.getContextPath() + "/nfts?page=1");
            return;
        }

        if ("PUT".equals(override)) {
            long id = parseLong(req.getParameter("id"), 0L);
            if (id <= 0) { resp.sendRedirect(req.getContextPath() + "/nfts?page=1"); return; }
            NftEntity n = readEntityFromRequest(req);
            repo.update(id, n);
            resp.sendRedirect(req.getContextPath() + "/nfts?page=1");
            return;
        }


        NftEntity n = readEntityFromRequest(req);

        if (n.getName() == null || n.getName().trim().isEmpty() || n.getPrice() < 0) {
            resp.sendRedirect(req.getContextPath() + "/nfts?page=1");
            return;
        }
        repo.save(n);
        resp.sendRedirect(req.getContextPath() + "/nfts?page=1");
    }


    private NftEntity readEntityFromRequest(HttpServletRequest req) {
        String name        = pick(req, "name");
        String description = pick(req, "description");
        String image       = pick(req, "image", "image_url");
        double price       = parseDouble(pick(req, "price"), 0.0);
        String createBy    = pick(req, "createBy", "create_by");
        String category    = pick(req, "category", "category_id");
        String owner       = pick(req, "owner_address");
        String status      = pick(req, "status");
        Date createDate    = parseDate(pick(req, "createDate", "created_at"));

        NftEntity n = new NftEntity();
        n.setName(safe(name));
        n.setDescription(safe(description));
        n.setImage(safe(image));
        n.setPrice(price);
        n.setCreateBy(safe(createBy));
        n.setCategory(safe(category));
        n.setOwner_address(safe(owner));
        // 🔧 FIX #3: isBlank() -> trim().isEmpty()
        if (status == null || status.trim().isEmpty()) status = "OnSell";
        n.setStatus(status.trim());
        n.setCreateDate(createDate != null ? createDate : new Date());
        return n;
    }

    private String pick(HttpServletRequest req, String... keys) {
        for (String k : keys) {
            String v = req.getParameter(k);
            if (v != null) return v;
        }
        return null;
    }

    private List<NftEntity> safeList(List<NftEntity> in) {
        return (in == null) ? Collections.<NftEntity>emptyList() : in;
    }

    private String safe(String s) {
        return s == null ? "" : s.trim();
    }

    private int parseInt(String s, int def) {
        try { return Integer.parseInt(s); } catch (Exception e) { return def; }
    }

    private long parseLong(String s, long def) {
        try { return Long.parseLong(s); } catch (Exception e) { return def; }
    }

    private double parseDouble(String s, double def) {
        try { return Double.parseDouble(s); } catch (Exception e) { return def; }
    }

    private Date parseDate(String s) {

        if (s == null || s.trim().isEmpty()) return null;
        try { return DATE_UI.parse(s.trim()); } catch (ParseException e) { return null; }
    }
}
