package com.t2404e.ntfproject.repository;

import com.t2404e.ntfproject.entity.NftEntity;
import com.t2404e.ntfproject.helper.MySqlHelper;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MySqlNftRepository implements NftRepository {


    private NftEntity mapRow(ResultSet rs) throws SQLException {
        NftEntity n = new NftEntity();
        n.setId(rs.getLong("id"));
        n.setName(rs.getString("name"));
        n.setDescription(rs.getString("description"));
        n.setImage(rs.getString("image"));                  // cột image
        n.setPrice(rs.getDouble("price"));
        n.setCreateDate(rs.getTimestamp("created_at"));     // cột created_at
        n.setCreateBy(rs.getString("created_by"));
        n.setCategory(rs.getString("category_id"));
        n.setOwner_address(rs.getString("owner_address"));
        n.setStatus(rs.getString("status"));
        return n;
    }


    @Override
    public NftEntity save(NftEntity e) {
        final String sql = "INSERT INTO nfts " +
                "(name, description, image, price, created_at, created_by, category_id, owner_address, status) " +
                "VALUES (?,?,?,?,?,?,?,?,?)";

        Connection con = MySqlHelper.getConnection(); // ❗ KHÔNG đóng connection này
        try (PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, e.getName());
            ps.setString(2, e.getDescription());
            ps.setString(3, e.getImage()); // map vào cột image
            ps.setDouble(4, e.getPrice());
            ps.setTimestamp(5, new Timestamp(
                    (e.getCreateDate() != null ? e.getCreateDate() : new java.util.Date()).getTime()
            ));
            ps.setString(6, e.getCreateBy());
            ps.setString(7, e.getCategory());
            ps.setString(8, e.getOwner_address());
            ps.setString(9, e.getStatus());

            int affected = ps.executeUpdate();
            if (affected == 0) throw new SQLException("Insert NFT failed, no rows affected.");

            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) e.setId(keys.getLong(1));
            }
            return e;
        } catch (SQLException ex) {
            throw new RuntimeException("save failed", ex);
        }
    }


    @Override
    public NftEntity findById(long id) {
        final String sql = "SELECT id, name, description, image, price, created_at, created_by, " +
                "category_id, owner_address, status FROM nfts WHERE id = ?";

        Connection con = MySqlHelper.getConnection(); // ❗ KHÔNG đóng
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException ex) {
            throw new RuntimeException("findById failed", ex);
        }
        return null;
    }


    @Override
    public List<NftEntity> findAll() {
        final String sql = "SELECT id, name, description, image, price, created_at, created_by, " +
                "category_id, owner_address, status FROM nfts ORDER BY id DESC";
        List<NftEntity> list = new ArrayList<>();

        Connection con = MySqlHelper.getConnection(); // ❗ KHÔNG đóng
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException ex) {
            throw new RuntimeException("findAll failed", ex);
        }
        return list;
    }


    @Override
    public boolean delete(long id) {
        final String sql = "DELETE FROM nfts WHERE id = ?";

        Connection con = MySqlHelper.getConnection(); // ❗ KHÔNG đóng
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            throw new RuntimeException("delete failed", ex);
        }
    }


    @Override
    public void update(long id, NftEntity e) {
        final String sql = "UPDATE nfts SET " +
                "name=?, description=?, image=?, price=?, created_at=?, created_by=?, " +
                "category_id=?, owner_address=?, status=? WHERE id=?";

        Connection con = MySqlHelper.getConnection(); // ❗ KHÔNG đóng
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, e.getName());
            ps.setString(2, e.getDescription());
            ps.setString(3, e.getImage()); // map vào cột image
            ps.setDouble(4, e.getPrice());
            ps.setTimestamp(5, new Timestamp(
                    (e.getCreateDate() != null ? e.getCreateDate() : new java.util.Date()).getTime()
            ));
            ps.setString(6, e.getCreateBy());
            ps.setString(7, e.getCategory());
            ps.setString(8, e.getOwner_address());
            ps.setString(9, e.getStatus());
            ps.setLong(10, id);

            ps.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("update failed", ex);
        }
    }


    public List<NftEntity> findPage(int page, int pageSize) {
        final String sql = "SELECT id, name, description, image, price, created_at, created_by, " +
                "category_id, owner_address, status FROM nfts ORDER BY id DESC LIMIT ? OFFSET ?";
        List<NftEntity> list = new ArrayList<>();
        int limit = Math.max(1, pageSize);
        int offset = Math.max(0, (Math.max(1, page) - 1) * limit);

        Connection con = MySqlHelper.getConnection(); // ❗ KHÔNG đóng
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limit);
            ps.setInt(2, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException ex) {
            throw new RuntimeException("findPage failed", ex);
        }
        return list;
    }

    public long countAll() {
        final String sql = "SELECT COUNT(*) FROM nfts";
        Connection con = MySqlHelper.getConnection(); // ❗ KHÔNG đóng
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getLong(1) : 0L;
        } catch (SQLException ex) {
            throw new RuntimeException("countAll failed", ex);
        }
    }
}
