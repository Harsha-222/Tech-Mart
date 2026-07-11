package lk.techmart.service;

import jakarta.ejb.Remote;
import lk.techmart.entity.User;
import java.util.List;

@Remote
public interface UserService {
    boolean registerUser(User user);
    User loginUser(String email, String password);
    long getUserCount();
    List<User> getAllUsers();
    void deleteUser(int id);
    void updateUser(User user);
}
