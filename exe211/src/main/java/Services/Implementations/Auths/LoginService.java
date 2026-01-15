package Services.Implementations.Auths;

import DAO.UserDAO;
import Services.Interfaces.Auths.ILoginService;

public class LoginService implements ILoginService {
    private final UserDAO userDao = new UserDAO();

    @Override
    public boolean login (String username, String password){
        // validate
        if (username == null || username.trim().isEmpty()
        || password == null || password.trim().isEmpty()){
            return false;
        }

        return userDao.existUser(username, password);
    }
}
