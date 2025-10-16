<%-- Created: 2025-10-16 --%>
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%
    // ===== Helper & Fallbacks =====
%><%!
    private String esc(String s){
        if(s == null) return "";
        return s.replace("&","&amp;")
                .replace("<","&lt;")
                .replace(">","&gt;")
                .replace("\"","&quot;");
    }
%><%
    // Lấy dữ liệu từ Servlet
    java.util.List<?> raw = (java.util.List<?>) request.getAttribute("nfts");
    java.util.List<?> nfts = (raw != null) ? raw : java.util.Collections.emptyList();

    Integer pageObj = (Integer) request.getAttribute("page");
    int Page = (pageObj != null) ? pageObj : 1;  // <-- đồng nhất tên biến: page

    Integer tpObj = (Integer) request.getAttribute("totalPages");
    int totalPages = (tpObj != null) ? tpObj : 1;

    String baseUrl = (String) request.getAttribute("baseUrl");
    if (baseUrl == null || baseUrl.trim().isEmpty()) baseUrl = request.getContextPath() + "/nfts";

    java.text.SimpleDateFormat df = new java.text.SimpleDateFormat("dd/MM/yyyy");
    java.text.DecimalFormat nf = new java.text.DecimalFormat("#,##0.##");

    // Tính range phân trang (hiển thị +-2 trang quanh hiện tại)
    int start = Math.max(1, Page - 2);
    int end   = Math.min(totalPages, Page + 2);
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>NFT Gallery</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <!-- Font (tùy chọn) -->
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" rel="stylesheet">

    <style>
        :root{
            --bg: #0b0f14;
            --card: #121826;
            --muted: #9AA4B2;
            --text: #E6EEF8;
            --primary: #4F8AF0;
            --primary-hover: #3f73c7;
            --danger: #e35d6a;
            --danger-hover: #c44f5a;
            --radius: 16px;
            --shadow: 0 10px 30px rgba(0,0,0,.35);
        }
        *{box-sizing:border-box}
        html,body{margin:0;padding:0;font-family:Inter,system-ui,-apple-system,Segoe UI,Roboto,"Helvetica Neue",Arial,sans-serif;background:linear-gradient(180deg,#0b0f14 0%,#0b0f14 30%,#0f1624 100%);color:var(--text)}
        a{color:inherit;text-decoration:none}
        img{max-width:100%;display:block}

        /* Header */
        .header{position:sticky;top:0;z-index:50;backdrop-filter:saturate(140%) blur(8px);background:rgba(18,24,38,.7);border-bottom:1px solid rgba(154,164,178,.12)}
        .header-inner{max-width:1200px;margin:auto;padding:14px 20px;display:flex;align-items:center;gap:16px;justify-content:space-between}
        .brand{display:flex;align-items:center;gap:12px}
        .brand-logo{width:36px;height:36px;border-radius:10px;background:linear-gradient(135deg,#6d8cff,#22d1ee);box-shadow:0 6px 18px rgba(34,209,238,.35)}
        .brand-title{font-weight:700;letter-spacing:.3px}
        .actions{display:flex;align-items:center;gap:10px}
        .btn{border:0;border-radius:12px;padding:10px 14px;font-weight:600;cursor:pointer;transition:.2s;display:inline-flex;align-items:center;gap:8px}
        .btn-primary{background:var(--primary);color:#fff;box-shadow:0 8px 20px rgba(79,138,240,.35)}
        .btn-primary:hover{background:var(--primary-hover);transform:translateY(-1px)}
        .btn-outline{background:transparent;border:1px solid rgba(154,164,178,.2);color:var(--text)}
        .btn-outline:hover{border-color:rgba(154,164,178,.35)}
        .btn-danger{background:var(--danger);color:#fff}
        .btn-danger:hover{background:var(--danger-hover)}
        .btn-ghost{background:transparent;color:var(--text);opacity:.9}
        .btn-ghost:hover{opacity:1}

        .container{max-width:1200px;margin:24px auto;padding:0 20px}
        .toolbar{display:flex;align-items:center;justify-content:space-between;margin-bottom:18px;gap:12px;flex-wrap:wrap}
        .hint{color:var(--muted);font-size:14px}

        /* Grid */
        .grid{display:grid;gap:18px}
        @media (min-width:1200px){ .grid{grid-template-columns:repeat(5,minmax(0,1fr));} }
        @media (min-width:900px) and (max-width:1199px){ .grid{grid-template-columns:repeat(4,minmax(0,1fr));} }
        @media (min-width:700px) and (max-width:899px){ .grid{grid-template-columns:repeat(3,minmax(0,1fr));} }
        @media (min-width:520px) and (max-width:699px){ .grid{grid-template-columns:repeat(2,minmax(0,1fr));} }
        @media (max-width:519px){ .grid{grid-template-columns:1fr;} }

        .card{background:linear-gradient(180deg,rgba(255,255,255,.02),rgba(255,255,255,.01));border:1px solid rgba(154,164,178,.12);border-radius:var(--radius);overflow:hidden;box-shadow:var(--shadow);display:flex;flex-direction:column;transition:transform .15s ease,border-color .15s ease}
        .card:hover{transform:translateY(-3px);border-color:rgba(154,164,178,.25)}
        .thumb{position:relative;aspect-ratio:4/3;background:#0e1422}
        .thumb img{width:100%;height:100%;object-fit:cover}
        .badge{position:absolute;top:10px;left:10px;background:rgba(31,191,116,.15);color:#b9f6dc;border:1px solid rgba(31,191,116,.35);padding:4px 8px;border-radius:999px;font-size:12px;font-weight:700;letter-spacing:.3px;text-transform:uppercase}
        .card-body{padding:14px 14px 10px;display:flex;flex-direction:column;gap:8px}
        .title{font-weight:700;line-height:1.3}
        .desc{font-size:14px;color:var(--muted);line-height:1.45;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
        .meta{display:flex;flex-wrap:wrap;gap:10px;margin-top:4px}
        .pill{border:1px solid rgba(154,164,178,.2);color:var(--muted);border-radius:999px;padding:4px 8px;font-size:12px}
        .price{font-weight:700;margin-top:2px}
        .owner{color:var(--muted);font-size:13px;word-break:break-all}
        .card-actions{display:flex;gap:10px;padding:12px 14px 14px}
        .card-actions .btn{flex:1;justify-content:center}

        /* Pagination */
        .pagination{display:flex;align-items:center;justify-content:center;gap:8px;margin:26px 0;flex-wrap:wrap}
        .page-btn{border:1px solid rgba(154,164,178,.2);background:transparent;color:var(--text);padding:8px 12px;border-radius:10px;transition:.15s}
        .page-btn.disabled{opacity:.4;pointer-events:none}
        .page-current{background:var(--primary);border-color:transparent;color:#fff}

        /* Modal */
        .modal-backdrop{position:fixed;inset:0;background:rgba(0,0,0,.55);display:none;align-items:center;justify-content:center;padding:20px;z-index:100}
        .modal{width:100%;max-width:720px;background:#121826;border:1px solid rgba(154,164,178,.15);border-radius:18px;box-shadow:var(--shadow)}
        .modal-header{display:flex;align-items:center;justify-content:space-between;padding:16px 18px;border-bottom:1px solid rgba(154,164,178,.12)}
        .modal-title{font-weight:700}
        .modal-body{padding:18px}
        .modal-footer{display:flex;gap:10px;justify-content:flex-end;padding:14px 18px;border-top:1px solid rgba(154,164,178,.12)}
        .close-x{background:transparent;border:0;color:var(--muted);font-size:22px;cursor:pointer}

        .form-grid{display:grid;gap:14px;grid-template-columns:1fr 1fr}
        @media (max-width:700px){ .form-grid{grid-template-columns:1fr;} }
        label{font-size:14px;color:var(--muted);display:block;margin-bottom:6px}
        input[type="text"],input[type="number"],input[type="date"],textarea,select{width:100%;padding:10px 12px;border-radius:10px;border:1px solid rgba(154,164,178,.2);background:#0c1320;color:var(--text)}
        input:focus,textarea:focus,select:focus{outline:none;box-shadow:0 0 0 3px rgba(79,138,240,.35);border-color:transparent}
        textarea{min-height:94px;resize:vertical}
    </style>
</head>
<body>

<header class="header">
    <div class="header-inner">
        <div class="brand">
            <div class="brand-logo" aria-hidden="true"></div>
            <div class="brand-title">NFT Gallery</div>
        </div>
        <div class="actions">
            <button class="btn btn-primary" id="btnOpenCreate">➕ Thêm NFT</button>
            <a class="btn btn-outline" href="<%= request.getContextPath() %>/">Trang chủ</a>
        </div>
    </div>
</header>

<main class="container">
    <div class="toolbar">
        <form method="get" action="<%= baseUrl %>" class="actions" style="gap:8px">
            <input type="text" name="q" placeholder="Tìm theo tên, danh mục, chủ sở hữu..." aria-label="Tìm kiếm">
            <button class="btn btn-outline" type="submit">Tìm</button>
        </form>
    </div>

    <!-- Lưới sản phẩm -->
    <div class="grid">
        <%
            for (Object o : nfts) {
                Object n = o;

                java.lang.Class<?> c = n.getClass();
                java.lang.reflect.Method g = null;
                java.util.Date created_at = null;

                String id = "";
                String name = "";
                String description = "";
                String image = "";
                double price = 0.0;
                String createBy = "";
                String category = "";
                String owner_address = "";
                String status = null;

                try {
                    g = c.getMethod("getId");            Object idObj = g.invoke(n); id = (idObj==null)?"":String.valueOf(idObj);
                    g = c.getMethod("getName");          Object nv = g.invoke(n); name = (nv==null)?"":nv.toString();
                    g = c.getMethod("getDescription");   Object dv = g.invoke(n); description = (dv==null)?"":dv.toString();
                    g = c.getMethod("getImage");         Object iv = g.invoke(n); image = (iv==null)?"":iv.toString(); // entity.getImage() map image_url
                    g = c.getMethod("getPrice");         Object pv = g.invoke(n); price = (pv==null)?0.0:((pv instanceof Number)?((Number)pv).doubleValue():Double.parseDouble(pv.toString()));
                    g = c.getMethod("getCreateDate");    Object cd = g.invoke(n); created_at = (java.util.Date) cd;   // entity.getCreateDate() map created_at
                    g = c.getMethod("getCreateBy");      Object cb = g.invoke(n); createBy = (cb==null)?"":cb.toString();
                    g = c.getMethod("getCategory");      Object cg = g.invoke(n); category = (cg==null)?"":cg.toString();
                    g = c.getMethod("getOwner_address"); Object ow = g.invoke(n); owner_address = (ow==null)?"":ow.toString();
                    try { g = c.getMethod("getStatus"); Object st = g.invoke(n); status = (st==null)?null:st.toString(); } catch (NoSuchMethodException ignore) {}
                } catch (Exception ignore){}

                String statusShow = (status==null || status.trim().isEmpty()) ? "OnSell" : status;
                String dateShow = (created_at==null) ? "" : df.format(created_at);
                String priceShow = nf.format(price);
        %>
        <article class="card">
            <div class="thumb">
                <img src="<%= esc(image.isEmpty()? "https://via.placeholder.com/640x480?text=No+Image" : image) %>" alt="<%= esc(name) %>" loading="lazy">
                <span class="badge"><%= esc(statusShow) %></span>
            </div>
            <div class="card-body">
                <div class="title"><%= esc(name) %></div>
                <div class="desc"><%= esc(description) %></div>
                <div class="meta">
                    <span class="pill">Danh mục:&nbsp;<strong><%= esc(category) %></strong></span>
                    <span class="pill"><%= esc(dateShow) %></span>
                </div>
                <div class="price"><%= esc(priceShow) %> <span style="color:var(--muted);font-weight:600">ETH</span></div>
                <div class="owner">Chủ: <span><%= esc(owner_address) %></span></div>
                <div class="owner">Tác giả: <%= esc(createBy) %></div>
            </div>
            <div class="card-actions">
                <button
                        class="btn btn-primary editBtn"
                        data-id="<%= esc(id) %>"
                        data-name="<%= esc(name) %>"
                        data-description="<%= esc(description) %>"
                        data-image="<%= esc(image) %>"
                        data-price="<%= price %>"
                        data-createdate="<%= (created_at==null) ? "" : new java.text.SimpleDateFormat("yyyy-MM-dd").format(created_at) %>"
                        data-createby="<%= esc(createBy) %>"
                        data-category="<%= esc(category) %>"
                        data-owner_address="<%= esc(owner_address) %>"
                        data-status="<%= esc(statusShow) %>"
                >✏️ Edit</button>

                <!-- DELETE: gửi vào /nfts với _method=DELETE -->
                <form method="post" action="<%= request.getContextPath() %>/nfts" style="margin:0;flex:1" onsubmit="return confirm('Xóa NFT này?');">
                    <input type="hidden" name="_method" value="DELETE">
                    <input type="hidden" name="id" value="<%= esc(id) %>">
                    <button type="submit" class="btn btn-danger">🗑️ Delete</button>
                </form>
            </div>
        </article>
        <% } // end for %>
    </div>

    <!-- Phân trang -->
    <nav class="pagination" aria-label="Pagination">
        <a class="page-btn <%= (Page<=1)?"disabled":"" %>" href="<%= (Page<=1) ? "#" : (baseUrl + "?page=1") %>">«</a>
        <a class="page-btn <%= (Page<=1)?"disabled":"" %>" href="<%= (Page<=1) ? "#" : (baseUrl + "?page=" + (Page-1)) %>">‹</a>

        <% for (int i = start; i <= end; i++) { %>
        <a class="page-btn <%= (i==Page)?"page-current":"" %>" href="<%= baseUrl + "?page=" + i %>"><%= i %></a>
        <% } %>

        <a class="page-btn <%= (Page>=totalPages)?"disabled":"" %>" href="<%= (Page>=totalPages) ? "#" : (baseUrl + "?page=" + (Page+1)) %>">›</a>
        <a class="page-btn <%= (Page>=totalPages)?"disabled":"" %>" href="<%= (Page>=totalPages) ? "#" : (baseUrl + "?page=" + (totalPages)) %>">»</a>
    </nav>
</main>

<!-- Modal Add/Edit -->
<div class="modal-backdrop" id="modalBackdrop" aria-hidden="true">
    <div class="modal" role="dialog" aria-modal="true" aria-labelledby="modalTitle">
        <div class="modal-header">
            <div class="modal-title" id="modalTitle">Thêm NFT</div>
            <button class="close-x" type="button" aria-label="Đóng" onclick="closeModal()">✕</button>
        </div>

        <!-- CREATE/UPDATE: luôn gửi vào /nfts, override bằng _method -->
        <form id="nftForm" method="post" action="<%= request.getContextPath() %>/nfts">
            <input type="hidden" name="_method" id="f__method" value="POST"><!-- POST|PUT -->
            <input type="hidden" name="id" id="f_id">
            <div class="modal-body">
                <div class="form-grid">
                    <div>
                        <label for="f_name">Tên NFT</label>
                        <input type="text" id="f_name" name="name" required>
                    </div>
                    <div>
                        <label for="f_price">Giá (ETH)</label>
                        <input type="number" id="f_price" name="price" step="0.0001" min="0" required>
                    </div>
                    <div style="grid-column:1/-1">
                        <label for="f_description">Mô tả</label>
                        <textarea id="f_description" name="description" placeholder="Câu chuyện, kỹ thuật..."></textarea>
                    </div>
                    <div>
                        <label for="f_image">Ảnh (URL)</label>
                        <input type="text" id="f_image" name="image" placeholder="https://...">
                    </div>
                    <div>
                        <label for="f_category">Danh mục</label>
                        <input type="text" id="f_category" name="category" placeholder="Oil Painting, Generative...">
                    </div>
                    <div>
                        <label for="f_owner">Địa chỉ ví chủ sở hữu</label>
                        <input type="text" id="f_owner" name="owner_address" placeholder="0x...">
                    </div>
                    <div>
                        <label for="f_status">Trạng thái</label>
                        <select id="f_status" name="status">
                            <option value="OnSell">OnSell</option>
                            <option value="Sold">Sold</option>
                            <option value="NotForSale">NotForSale</option>
                        </select>
                    </div>
                    <div>
                        <label for="f_createBy">Tác giả</label>
                        <input type="text" id="f_createBy" name="createBy">
                    </div>
                    <div>
                        <label for="f_date">Ngày tạo</label>
                        <input type="date" id="f_date" name="createDate" value="<%= new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date()) %>">
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-ghost" onclick="closeModal()">Hủy</button>
                <button type="submit" class="btn btn-primary" id="submitBtn">Lưu</button>
            </div>
        </form>
    </div>
</div>

<script>
    const modalBackdrop = document.getElementById('modalBackdrop');
    const form = document.getElementById('nftForm');
    const modalTitle = document.getElementById('modalTitle');
    const submitBtn = document.getElementById('submitBtn');

    const f__method   = document.getElementById('f__method');
    const f_id        = document.getElementById('f_id');
    const f_name      = document.getElementById('f_name');
    const f_description = document.getElementById('f_description');
    const f_image     = document.getElementById('f_image');
    const f_price     = document.getElementById('f_price');
    const f_date      = document.getElementById('f_date');
    const f_createBy  = document.getElementById('f_createBy');
    const f_category  = document.getElementById('f_category');
    const f_owner     = document.getElementById('f_owner');
    const f_status    = document.getElementById('f_status');

    function showModal(){
        modalBackdrop.style.display = 'flex';
        modalBackdrop.setAttribute('aria-hidden','false');
        document.body.style.overflow = 'hidden';
    }
    function closeModal(){
        modalBackdrop.style.display = 'none';
        modalBackdrop.setAttribute('aria-hidden','true');
        document.body.style.overflow = '';
    }

    function openCreateModal(){
        modalTitle.textContent = 'Thêm NFT';
        submitBtn.textContent = 'Tạo mới';
        form.action = '<%= request.getContextPath() %>/nfts'; // 1 endpoint duy nhất
        f__method.value = 'POST'; // tạo mới
        f_id.value = '';
        f_name.value = '';
        f_description.value = '';
        f_image.value = '';
        f_price.value = '';
        f_date.value = new Date().toISOString().slice(0,10);
        f_createBy.value = '';
        f_category.value = '';
        f_owner.value = '';
        f_status.value = 'OnSell';
        showModal();
    }

    function openEditModalFromBtn(btn){
        modalTitle.textContent = 'Sửa NFT';
        submitBtn.textContent = 'Cập nhật';
        form.action = '<%= request.getContextPath() %>/nfts'; // 1 endpoint duy nhất
        f__method.value = 'PUT';  // cập nhật

        f_id.value = btn.dataset.id || '';
        f_name.value = btn.dataset.name || '';
        f_description.value = btn.dataset.description || '';
        f_image.value = btn.dataset.image || '';
        f_price.value = btn.dataset.price || '';
        f_date.value = btn.dataset.createdate || '';
        f_createBy.value = btn.dataset.createby || '';
        f_category.value = btn.dataset.category || '';
        f_owner.value = btn.dataset.owner_address || '';
        f_status.value = btn.dataset.status || 'OnSell';
        showModal();
    }

    document.getElementById('btnOpenCreate').addEventListener('click', openCreateModal);
    modalBackdrop.addEventListener('click', (e)=>{ if(e.target === modalBackdrop) closeModal(); });

    // Gắn handler cho tất cả nút Edit
    Array.prototype.forEach.call(document.getElementsByClassName('editBtn'), function(b){
        b.addEventListener('click', function(){ openEditModalFromBtn(b); });
    });

    // Validate đơn giản
    form.addEventListener('submit', (e)=>{
        if(!f_name.value.trim()){
            alert('Vui lòng nhập Tên NFT');
            f_name.focus(); e.preventDefault(); return;
        }
        if(!f_price.value || Number(f_price.value) < 0){
            alert('Giá phải là số không âm');
            f_price.focus(); e.preventDefault(); return;
        }
    });
</script>

</body>
</html>
